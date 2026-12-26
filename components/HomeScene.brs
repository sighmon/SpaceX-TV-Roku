sub init()
    m.top.backgroundURI = ""
    m.top.backgroundColor = "0x080C13FF"
    m.grid = m.top.findNode("grid")
    m.status = m.top.findNode("status")
    m.clock = m.top.findNode("clock")
    m.player = m.top.findNode("player")
    m.grid.observeField("itemSelected", "selectVideo")
    m.player.observeField("state", "playerChanged")
    m.hasJumpButtons = m.player.hasField("playbackActionButtons") and m.player.hasField("playbackActionButtonSelected")
    if m.hasJumpButtons
        m.player.observeField("duration", "updateJumps")
        m.player.observeField("playbackActionButtonSelected", "jumpReplay")
    end if
    m.top.setFocus(true)
    m.cards = []
    m.launch = invalid
    m.feed = CreateObject("roSGNode", "FeedTask")
    m.schedule = CreateObject("roSGNode", "FeedTask")
    m.schedule.schedule = true
    m.feed.observeField("result", "showCards")
    m.schedule.observeField("result", "setLaunch")
    tick = m.top.findNode("tick")
    tick.observeField("fire", "showTime")
    tick.control = "start"
    refresh = m.top.findNode("refresh")
    refresh.observeField("fire", "reload")
    refresh.control = "start"
    reload()
end sub

sub reload()
    if m.player.visible then return
    if m.feed.state <> "run"
        m.status.text = "Loading Space TV..."
        m.feed.control = "run"
    end if
    if m.schedule.state <> "run" then m.schedule.control = "run"
end sub

sub showCards()
    if m.player.visible then return
    cards = m.feed.result.cards
    if cards.count() = 0
        m.status.text = "No videos returned. Press * to retry."
        return
    end if
    root = CreateObject("roSGNode", "ContentNode")
    focusIndex = 0
    previous = m.grid.itemFocused
    for i = 0 to cards.count() - 1
        card = cards[i]
        item = root.createChild("ContentNode")
        item.title = card.title
        item.hdPosterUrl = card.image
        item.shortDescriptionLine1 = card.badge
        if previous >= 0 and previous < m.cards.count()
            if m.cards[previous].title = card.title then focusIndex = i
        end if
    end for
    m.cards = cards
    m.grid.content = root
    m.grid.jumpToItem = focusIndex
    m.grid.setFocus(true)
    hints()
end sub

sub hints()
    m.status.text = "OK   Play video         *   Refresh         Back   Exit"
    if m.hasJumpButtons then m.status.text += "         Pause long replays to jump"
end sub

sub selectVideo()
    card = m.cards[m.grid.itemSelected]
    if card.url = ""
        m.status.text = "Webcast has not started. Press * to refresh."
        return
    end if
    m.backup = card.backup
    m.title = card.title
    startVideo(card.url, card.badge = "LIVE")
end sub

sub startVideo(url, isLive)
    item = CreateObject("roSGNode", "ContentNode")
    item.title = m.title
    item.url = url
    item.streamFormat = formatFor(url)
    item.live = isLive
    m.isLive = isLive
    m.jumpsEnabled = false
    if m.hasJumpButtons then m.player.playbackActionButtons = []
    m.player.content = item
    m.player.visible = true
    m.player.setFocus(true)
    m.player.control = "play"
end sub

sub updateJumps()
    if not m.hasJumpButtons or not m.player.visible or m.isLive then return
    enabled = m.player.duration >= 3600
    if enabled = m.jumpsEnabled then return
    m.jumpsEnabled = enabled
    if enabled
        m.player.playbackActionButtons = [{text: "Last 15 min"}, {text: "+1 hour"}, {text: "-1 hour"}]
    else
        m.player.playbackActionButtons = []
    end if
end sub

sub jumpReplay(event)
    if not m.player.visible or not m.jumpsEnabled or m.player.state <> "paused" then return
    position = m.player.position
    if position = invalid then return
    target = jumpTarget(event.getData(), position, m.player.duration)
    if target <> invalid then m.player.seek = target
end sub

sub playerChanged()
    if not m.player.visible then return
    if m.player.state = "playing"
        updateJumps()
    else if m.player.state = "finished"
        closeVideo()
    else if m.player.state = "error"
        print "Video error "; m.player.errorCode
        if formatFor(m.backup) <> ""
            url = m.backup
            m.backup = ""
            startVideo(url, false)
        else
            closeVideo()
            m.status.text = "Playback failed. Press * to refresh or choose another video."
        end if
    end if
end sub

sub closeVideo()
    m.player.visible = false
    m.player.control = "stop"
    m.grid.setFocus(true)
    hints()
end sub

function onKeyEvent(key, press)
    if not press then return false
    if key = "back" and m.player.visible
        closeVideo()
        return true
    else if key = "options" and not m.player.visible
        reload()
        return true
    end if
    return false
end function

sub setLaunch()
    m.launch = m.schedule.result
    showTime()
end sub

function twoDigits(value)
    return right("0" + int(value).toStr(), 2)
end function

sub showTime()
    if m.launch = invalid then return
    delta = m.launch.epoch - CreateObject("roDateTime").AsSeconds()
    if delta <= 0
        m.clock.text = ""
        return
    end if
    days = int(delta / 86400)
    hours = twoDigits((delta mod 86400) / 3600)
    minutes = twoDigits((delta mod 3600) / 60)
    m.clock.text = m.launch.title + "    T- " + days.toStr() + "d " + hours + ":" + minutes + ":" + twoDigits(delta mod 60)
end sub
