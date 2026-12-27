sub Main()
    post = {id: "1", text: "Flight https://example.org"}
    first = {data: [post]}
    video = {streamURL:"https://example.org/a.m3u8?b", contentKind:"video", hasUsableContent:true, isLive:true, expiresAt:"2026-01-01T00:00:00Z"}
    entries = {"post:1":video}
    cache = {processed_cards:{version:5,entries:entries}, pinned:first, timeline:first}
    cards = cardsFrom(cache, 1700000000)
    if cards.count() <> 1 then return
    if cards[0].title <> "Flight" or cards[0].badge <> "LIVE" then return
    if cardsFrom(cache, 1800000000)[0].badge = "LIVE" then return
    video.streamURL = invalid
    video.isLive = false
    if cardsFrom(cache, 1800000000)[0].badge <> "UPCOMING" then return
    video.contentKind = "gallery"
    if cardsFrom(cache, 0).count() <> 0 then return
    film = {title:"Film", fhdStreamingLink:"https://example.org/f.m3u8", hdLink:"https://example.org/f.mp4"}
    cache.starship_playlist = {title:"Starship", media:[film]}
    card = cardsFrom(cache, 0)[0]
    if formatFor(card.url) <> "hls" or formatFor(card.backup) <> "mp4" then return
    if https("http://example.org") <> "" then return
    uhd = "https://example.org/3840x2160/clip.mp4"
    hd = "https://example.org/1280x720/clip.mp4"
    adaptive = "https://example.org/clip.m3u8?v=1"
    other = {variants:[{url:"https://example.org/1280x720/other.mp4"}]}
    clip = {variants:[{url:hd},{url:adaptive},{url:uhd}]}
    first.includes = {media:[other,clip]}
    video.contentKind = "video"
    video.streamURL = uhd
    selected = cardsFrom(cache, 0)[0]
    if selected.url <> hd or selected.backup <> adaptive then return
    if clipSources(first, film.hdLink).url <> film.hdLink then return
    if jumpTarget(0, 0, 79200) <> 78300 then return
    if jumpTarget(1, 240, 79200) <> 3840 then return
    if jumpTarget(2, 4000, 79200) <> 400 then return
    if jumpTarget(2, 60, 79200) <> 0 then return
    if jumpTarget(1, 78000, 79200) <> 79199 then return
    if jumpTarget(0, 0, 100) <> invalid then return
    tiles = [{correlationId:"a", title:"A"}, {correlationId:"b", title:"B"}]
    times = {a:{PrimaryLaunchDate:{Seconds:50}}, b:{TZeroPaused:true,TZeroLaunchDate:{Seconds:25},PrimaryLaunchWindow:{Open:{Seconds:40}}}}
    if nextLaunch(tiles, times, 10).epoch <> 40 then return
    if nextLaunch(tiles, times, 45).title <> "A" then return
    if nextLaunch(tiles, times, 51).epoch <> 0 then return
    photo = {media_key:"a", type:"photo", url:"https://example.org/a.jpg"}
    second = {media_key:"b", type:"photo", url:"https://example.org/b.jpg"}
    clip.media_key = "v"
    clip.type = "video"
    clip.preview_image_url = "https://example.org/preview.jpg"
    mixed = {id:"10", text:"Test https://example.org gallery", attachments:{media_keys:["b","v","a"]}}
    quoted = {id:"11", text:"Quoted", referenced_tweets:[{type:"quoted",id:"10"}]}
    own = {id:"12", text:"Own", attachments:{media_keys:["a"]}, referenced_tweets:quoted.referenced_tweets}
    photos = {id:"13", text:"Photos", attachments:{media_keys:["b","missing","a"]}}
    page = {data:[mixed,quoted,own,photos], includes:{tweets:[mixed],media:[photo,second,clip]}}
    result = cardsFrom({timeline:page}, 0)
    if result.count() <> 4 then return
    if result[0].caption <> "2 photos  ·  1 video" or result[0].title <> "Test gallery" then return
    if result[0].icon <> "collection" or result[0].image <> second.url then return
    if result[0].parts[1].url <> hd or result[0].parts[1].backup <> adaptive then return
    if result[1].parts[2].image <> photo.url or result[1].pinned then return
    if result[2].caption <> "1 photo" or result[2].parts.count() <> 1 then return
    if result[3].caption <> "2 photos" or result[3].icon <> "photo" then return
    if cardDate("2026-12-02T15:00:00Z", "") <> "Dec 2, 2026" then return
    if cards[0].parts <> invalid or not cards[0].pinned then return
    print "Feed tests passed"
end sub
