sub init()
    m.top.backgroundURI = ""
    m.top.backgroundColor = "0x080C13FF"
    m.grid = m.top.findNode("grid")
    m.status = m.top.findNode("status")
    m.clock = m.top.findNode("clock")
    m.player = m.top.findNode("player")
    m.viewer = m.top.findNode("viewer")
    m.media = m.top.findNode("media")
    m.details = m.top.findNode("details")
    m.controls = m.top.findNode("controls")
    m.hideDetails = m.top.findNode("hideDetails")
    m.hideDetails.observeField("fire", "hideDetails")
    m.media.observeField("loadStatus", "mediaChanged")
    m.grid.observeField("itemSelected", "selectCard")
    m.player.observeField("state", "playerChanged")
    m.jumpPending = false
    m.jumpTimer = m.top.findNode("jumpTimer")
    m.jumpTimer.observeField("fire", "restoreJumpFocus")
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
    if m.player.visible or m.viewer.visible then return
    if m.feed.state <> "run"
        m.status.text = "Loading Space TV..."
        m.feed.control = "run"
    end if
    if m.schedule.state <> "run" then m.schedule.control = "run"
end sub

sub showCards()
    if m.player.visible or m.viewer.visible then return
    cards = m.feed.result.cards
    if cards.count() = 0
        m.status.text = "No cards returned. Press * to retry."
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
        item.shortDescriptionLine2 = card.caption
        item.addFields({actionIcon:card.icon, pinned:card.pinned})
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
    m.status.text = "OK   Open         *   Refresh         Back   Exit"
    if m.hasJumpButtons then m.status.text += "         Pause long replays to jump"
end sub

sub selectCard()
    card = m.cards[m.grid.itemSelected]
    if card.parts <> invalid
        openViewer(card)
        return
    end if
    if card.url = ""
        m.status.text = "Webcast has not started. Press * to refresh."
        return
    end if
    m.backup = card.backup
    m.title = card.title
    startVideo(card.url, card.badge = "LIVE")
end sub

sub openViewer(card)
    m.collection = card
    m.index = 0
    m.viewer.visible = true
    m.top.setFocus(true)
    displayMedia()
end sub

sub displayMedia()
    part = m.collection.parts[m.index]
    count = m.collection.parts.count()
    m.top.findNode("mediaTitle").text = m.collection.title
    m.top.findNode("counter").text = (m.index + 1).toStr() + " / " + count.toStr()
    m.top.findNode("playIcon").visible = part.kind = "video"
    m.media.uri = part.image
    showDetails()
end sub

sub showDetails()
    part = m.collection.parts[m.index]
    m.hideDetails.control = "stop"
    m.details.visible = true
    hint = ""
    if m.collection.parts.count() > 1 then hint = "Left / Right   Browse         "
    if part.kind = "video"
        hint += "OK   Play video"
    else if m.media.loadStatus = "failed"
        hint += "Photo unavailable"
    else
        hint += "OK   Hide details"
        if m.media.loadStatus = "ready" then m.hideDetails.control = "start"
    end if
    m.controls.text = hint + "         Back   Grid"
end sub

sub mediaChanged()
    if m.viewer.visible and not m.player.visible then showDetails()
end sub

sub hideDetails()
    m.details.visible = false
end sub

function viewerKey(key)
    if key = "back"
        m.viewer.visible = false
        m.hideDetails.control = "stop"
        m.media.uri = ""
        m.collection = invalid
        m.grid.setFocus(true)
        hints()
    else if key = "left" or key = "right"
        count = m.collection.parts.count()
        if count > 1
            stepBy = 1
            if key = "left" then stepBy = -1
            m.index = (m.index + stepBy + count) mod count
            displayMedia()
        end if
    else if key = "OK" or key = "play"
        part = m.collection.parts[m.index]
        if part.kind = "video"
            m.title = m.collection.title
            m.backup = part.backup
            startVideo(part.url, false)
        else if m.details.visible
            hideDetails()
        else
            showDetails()
        end if
    else
        return false
    end if
    return true
end function

sub startVideo(url, isLive)
    cancelJumpFocus()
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
    if target = invalid or m.jumpPending then return

    ' The focused pause button disappears on auto-resume. Keep Back routed
    ' to the scene until the player can accept remote input again.
    m.jumpPending = true
    m.top.setFocus(true)
    m.jumpTimer.control = "start"
    m.player.seek = target
end sub

sub cancelJumpFocus()
    if m.jumpPending <> true then return
    m.jumpPending = false
    m.jumpTimer.control = "stop"
end sub

' The one-shot timer also covers seeks that never signal a state change.
sub restoreJumpFocus()
    if m.jumpPending <> true then return
    cancelJumpFocus()
    if m.player.visible then m.player.setFocus(true)
end sub

sub playerChanged()
    if not m.player.visible then return
    if m.player.state = "playing"
        restoreJumpFocus()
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
            if m.viewer.visible
                m.controls.text = "Playback failed. Press OK to retry or Left / Right to browse."
            else
                m.status.text = "Playback failed. Press * to refresh or choose another video."
            end if
        end if
    end if
end sub

sub closeVideo()
    cancelJumpFocus()
    m.player.visible = false
    m.player.control = "stop"
    if m.viewer.visible
        m.top.setFocus(true)
        showDetails()
        return
    end if
    m.grid.setFocus(true)
    hints()
end sub

function onKeyEvent(key, press)
    if not press then return false
    if key = "back" and m.player.visible
        closeVideo()
        return true
    else if m.viewer.visible and not m.player.visible
        return viewerKey(key)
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
