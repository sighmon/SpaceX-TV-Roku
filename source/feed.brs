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

function cardsFrom(cache, now)
    live = []
    cards = []
    seen = {}
    if cache = invalid then return cards
    if cache.processed_cards <> invalid and cache.processed_cards.version = 5
        entries = cache.processed_cards.entries
        for each page in [cache.pinned, cache.timeline]
            if page <> invalid and page.data <> invalid and entries <> invalid
                for each post in page.data
                    entry = entries["post:" + post.id]
                    if entry <> invalid and entry.hasUsableContent = true and entry.contentKind = "video"
                        url = https(entry.streamURL)
                        upcoming = url = "" and entry.isLive = false
                        key = url
                        if upcoming then key = post.id
                        if not seen.doesExist(key) and (upcoming or formatFor(url) <> "")
                            seen[key] = true
                            title = post.text
                            linkStart = instr(1, title, "https://")
                            if linkStart > 0 then title = left(title, linkStart - 1)
                            title = title.trim()
                            if title = "" then title = "SpaceX broadcast"
                            badge = "SPACEX"
                            if upcoming then badge = "UPCOMING"
                            if entry.isLive = true and entry.expiresAt <> invalid
                                expiry = CreateObject("roDateTime")
                                expiry.FromISO8601String(entry.expiresAt)
                                if expiry.AsSeconds() > now then badge = "LIVE"
                            end if
                            sources = clipSources(page, url)
                            card = {title: title, badge: badge, image: https(entry.thumbnailURL), url: sources.url, backup: sources.backup}
                            if badge = "LIVE"
                                live.push(card)
                            else
                                cards.push(card)
                            end if
                        end if
                    end if
                end for
            end if
        end for
    end if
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
                    live.push({title: item.title, badge: ucase(playlist.title), image: image, url: url, backup: backup})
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
