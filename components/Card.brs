sub renderCard()
    item = m.top.itemContent
    m.top.findNode("art").uri = item.hdPosterUrl
    m.top.findNode("title").text = item.title
    badge = m.top.findNode("badge")
    badge.text = item.shortDescriptionLine1
    tag = m.top.findNode("tag")
    tag.width = badge.boundingRect().width + 20
    tag.color = "0x071220EE"
    if badge.text = "LIVE" then tag.color = "0xD32A39FF"
end sub

sub highlight()
    frame = m.top.findNode("frame")
    frame.color = "0x222C39FF"
    if m.top.focusPercent > 0.5 then frame.color = "0x73D9FFFF"
end sub
