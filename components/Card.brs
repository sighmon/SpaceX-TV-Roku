sub init()
    m.top.findNode("title").font.size = 21
    m.top.findNode("caption").font.size = 16
    m.top.findNode("badge").font.size = 15
end sub

sub renderCard()
    item = m.top.itemContent
    if item = invalid then return
    m.top.findNode("art").uri = item.hdPosterUrl
    m.top.findNode("title").text = item.title
    m.top.findNode("caption").text = item.shortDescriptionLine2
    m.top.findNode("action").uri = "pkg:/images/" + item.actionIcon + ".png"
    m.top.findNode("pin").visible = item.pinned
    status = m.top.findNode("status")
    state = item.shortDescriptionLine1
    status.visible = state = "LIVE" or state = "UPCOMING"
    if not status.visible then return
    badge = m.top.findNode("badge")
    pill = m.top.findNode("pill")
    w = 60
    badge.color = "0xFFFFFFFF"
    if state = "UPCOMING"
        w = 112
        badge.color = "0x080C13FF"
    end if
    x = 356 - w
    if item.pinned then x -= 38
    status.translation = [x,14]
    pill.width = w
    pill.uri = "pkg:/images/" + lcase(state) + ".png"
    badge.width = w
    badge.text = state
end sub

sub highlight()
    amount = m.top.focusPercent
    zoom = 1 + amount * 0.035
    m.top.findNode("tile").scale = [zoom, zoom]
    m.top.findNode("frame").opacity = amount
end sub
