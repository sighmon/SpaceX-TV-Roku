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
    print "Feed tests passed"
end sub
