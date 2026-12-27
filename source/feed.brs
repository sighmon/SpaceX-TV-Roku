function https(value)
    if type(value) = "String" or type(value) = "roString"
        if left(value, 8) = "https://" then return value
    end if
    return ""
end function

function formatFor(url)
    if instr(1, lcase(url), ".m3u8") > 0 then return "hls"
    if instr(1, lcase(url), ".mp4") > 0 then return "mp4"
    return ""
end function

' Only switch renditions when the cache URL identifies the exact same media.
' The X 4K and even some 1080p AVC files use Level 5 or higher.
function clipSources(page, url)
    result = {url: url, backup: ""}
    if formatFor(url) <> "mp4" then return result
    if page.includes = invalid or page.includes.media = invalid then return result
    for each media in page.includes.media
        if media.variants <> invalid
            matched = false
            hd = ""
            adaptive = ""
            for each variant in media.variants
                candidate = https(variant.url)
                if candidate = url then matched = true
                if formatFor(candidate) = "hls" then adaptive = candidate
                if formatFor(candidate) = "mp4" and instr(1, candidate, "/1280x720/") > 0 then hd = candidate
            end for
            if matched
                if hd <> "" then result.url = hd
                result.backup = adaptive
                return result
            end if
        end if
    end for
    return result
end function

function cardDate(value, fallback)
    if value = invalid or len(value) < 10 then return fallback
    months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
    month = val(mid(value, 6, 2))
    day = val(mid(value, 9, 2))
    if month < 1 or month > 12 or day < 1 or day > 31 then return fallback
    return months[month-1] + " " + day.toStr() + ", " + left(value, 4)
end function

function attachment(media)
    if media.type = "photo"
        image = https(media.url)
        if image <> "" then return {kind:"photo", image:image, url:"", backup:""}
    else if media.variants <> invalid
        hd = ""
        adaptive = ""
        best = ""
        rate = -1
        for each variant in media.variants
            candidate = https(variant.url)
            if formatFor(candidate) = "hls" then adaptive = candidate
            if formatFor(candidate) = "mp4"
                if instr(1, candidate, "/1280x720/") > 0 then hd = candidate
                if best = "" or (variant.bit_rate <> invalid and variant.bit_rate > rate)
                    best = candidate
                    if variant.bit_rate <> invalid then rate = variant.bit_rate
                end if
            end if
        end for
        if hd <> "" then best = hd
        if best = ""
            best = adaptive
            adaptive = ""
        end if
        if best <> "" then return {kind:"video", image:https(media.preview_image_url), url:best, backup:adaptive}
    end if
    return invalid
end function

function postItems(post, byKey)
    items = []
    if post.attachments <> invalid and post.attachments.media_keys <> invalid
        for each key in post.attachments.media_keys
            if byKey[key] <> invalid then items.push(byKey[key])
        end for
    end if
    return items
end function

function mediaIndex(page)
    byKey = {}
    if page.includes <> invalid and page.includes.media <> invalid
        for each media in page.includes.media
            if media.media_key <> invalid then byKey[media.media_key] = attachment(media)
        end for
    end if
    return byKey
end function

function resolveItems(page, post, byKey)
    items = postItems(post, byKey)
    if items.count() > 0 or post.referenced_tweets = invalid then return items
    if page.includes = invalid or page.includes.tweets = invalid then return items
    for each ref in post.referenced_tweets
        if ref.type = "quoted" or ref.type = "retweeted"
            for each tweet in page.includes.tweets
                if tweet.id = ref.id then return postItems(tweet, byKey)
            end for
        end if
    end for
    return items
end function

function mediaCount(n, noun)
    if n = 1 then return "1 " + noun
    return n.toStr() + " " + noun + "s"
end function

function galleryCard(items, postId)
    photos = 0
    image = ""
    for each part in items
        if part.kind = "photo" then photos++
        if image = "" then image = part.image
    end for
    videos = items.count() - photos
    icon = "collection"
    caption = mediaCount(videos, "video")
    if videos = 0
        icon = "photo"
        caption = mediaCount(photos, "photo")
    else if photos > 0
        caption = mediaCount(photos, "photo") + "  ·  " + caption
    end if
    return {key:"post:" + postId, badge:"", image:image, url:"", backup:"", icon:icon, caption:caption, parts:items}
end function

function postCard(page, post, entry, byKey, now)
    items = resolveItems(page, post, byKey)
    if items.count() > 1 or (items.count() = 1 and items[0].kind = "photo")
        return galleryCard(items, post.id)
    end if
    url = ""
    image = ""
    badge = "SPACEX"
    if entry <> invalid and entry.hasUsableContent = true and entry.contentKind = "video"
        url = https(entry.streamURL)
        image = https(entry.thumbnailURL)
        if entry.isLive = true and entry.expiresAt <> invalid
            expiry = CreateObject("roDateTime")
            expiry.FromISO8601String(entry.expiresAt)
            if expiry.AsSeconds() > now then badge = "LIVE"
        else if entry.isLive = false and url = ""
            badge = "UPCOMING"
        end if
    end if
    key = url
    if items.count() = 1 and formatFor(url) = ""
        sources = items[0]
        key = sources.url
        image = sources.image
        badge = "SPACEX"
    else if formatFor(url) <> "" or badge = "UPCOMING"
        sources = clipSources(page, url)
        if key = "" then key = post.id
    else
        return invalid
    end if
    icon = "play"
    if badge = "UPCOMING" then icon = "clock"
    return {key:key, badge:badge, icon:icon, caption:cardDate(post.created_at,"Broadcast"), image:image, url:sources.url, backup:sources.backup}
end function

function cardsFrom(cache, now)
    live = []
    cards = []
    seen = {}
    if cache = invalid then return cards
    entries = {}
    if cache.processed_cards <> invalid and cache.processed_cards.version = 5 and cache.processed_cards.entries <> invalid
        entries = cache.processed_cards.entries
    end if
    pinned = true
    for each page in [cache.pinned, cache.timeline]
        if page <> invalid and page.data <> invalid
            byKey = mediaIndex(page)
            for each post in page.data
                card = postCard(page, post, entries["post:" + post.id], byKey, now)
                if card <> invalid and not seen.doesExist(card.key)
                    seen[card.key] = true
                    card.pinned = pinned
                    card.title = CreateObject("roRegex", "https?://\S+", "i").replaceAll(post.text, "")
                    card.title = CreateObject("roRegex", "\s+", "").replaceAll(card.title, " ").trim()
                    if card.title = "" then card.title = "SpaceX"
                    if card.badge = "LIVE"
                        live.push(card)
                    else
                        cards.push(card)
                    end if
                end if
            end for
        end if
        pinned = false
    end for
    live.append(cards)
    for each playlist in [cache.starship_playlist, cache.starship_flight_tests_playlist, cache.starship_talks_playlist]
        if playlist <> invalid and playlist.media <> invalid
            for each item in playlist.media
                url = https(item.fhdStreamingLink)
                if url = "" then url = https(item.hdStreamingLink)
                backup = https(item.fhdLink)
                if backup = "" then backup = https(item.hdLink)
                if formatFor(url) = ""
                    url = backup
                    backup = ""
                end if
                if formatFor(url) <> "" and not seen.doesExist(url)
                    seen[url] = true
                    image = ""
                    if item.poster <> invalid
                        image = https(item.poster.url)
                        if item.poster.formats <> invalid and item.poster.formats.small <> invalid
                            image = https(item.poster.formats.small.url)
                        end if
                    end if
                    live.push({title: item.title, icon:"play", pinned:false, caption:cardDate(item.date,playlist.title), badge: ucase(playlist.title), image: image, url: url, backup: backup})
                end if
            end for
        end if
    end for
    return live
end function

function nextLaunch(tiles, times, now)
    best = {title: "", epoch: 0}
    if tiles = invalid or times = invalid then return best
    for each tile in tiles
        if tile.correlationId <> invalid
            timing = times[tile.correlationId]
            if timing <> invalid
                stamp = timing.TZeroLaunchDate
                if timing.TZeroPaused = true then stamp = invalid
                if stamp = invalid and timing.PrimaryLaunchWindow <> invalid then stamp = timing.PrimaryLaunchWindow.Open
                if stamp = invalid then stamp = timing.PrimaryLaunchDate
                if stamp <> invalid and stamp.Seconds <> invalid
                    t = stamp.Seconds
                    if t > now and (best.epoch = 0 or t < best.epoch)
                        title = tile.shortTitle
                        if title = invalid or title = "" then title = tile.title
                        best = {title: title, epoch: t}
                    end if
                end if
            end if
        end if
    end for
    return best
end function

function jumpTarget(action, position, duration)
    if duration < 3600 then return invalid
    if action = 0 then return duration - 900
    if action = 1
        if position + 3600 >= duration then return duration - 1
        return position + 3600
    end if
    if action = 2
        if position < 3600 then return 0
        return position - 3600
    end if
    return invalid
end function
