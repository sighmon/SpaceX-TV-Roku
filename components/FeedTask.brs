sub init()
    m.top.functionName = "fetch"
end sub

function getJson(url)
    transfer = CreateObject("roUrlTransfer")
    port = CreateObject("roMessagePort")
    transfer.SetMessagePort(port)
    transfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    transfer.InitClientCertificates()
    transfer.EnableEncodings(true)
    transfer.SetUrl(url)
    if transfer.AsyncGetToString()
        msg = wait(25000, port)
        if msg = invalid
            transfer.AsyncCancel()
        else if msg.GetResponseCode() = 200
            return ParseJson(msg.GetString())
        else
            print "HTTP failure "; msg.GetResponseCode()
        end if
    end if
    return invalid
end function

sub fetch()
    if m.top.schedule
        tiles = getJson("https://content.spacex.com/api/spacex-website/launches-page-tiles/upcoming")
        times = getJson("https://content.spacex.com/cms-assets/future_missions.json")
        m.top.result = nextLaunch(tiles, times, CreateObject("roDateTime").AsSeconds())
    else
        cache = getJson("https://www.sighmon.com/spacex-tv/x-cache.json")
        m.top.result = {cards: cardsFrom(cache, CreateObject("roDateTime").AsSeconds())}
    end if
end sub
