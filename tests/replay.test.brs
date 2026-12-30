' Model the pause menu losing focus as playback resumes after a seek.
sub Main()
    m.top = {setFocus: function(value)
        m.focused = value
    end function}
    m.player = {visible:true, state:"paused", duration:79200, position:0, setFocus:m.top.setFocus}
    m.grid = {setFocus:m.top.setFocus}
    m.viewer = {visible:false}
    m.status = {}
    m.jumpTimer = {}
    m.jumpPending = false
    m.hasJumpButtons = true
    m.isLive = false
    m.jumpsEnabled = false
    updateJumps()
    action = {getData: function()
        return m.choice
    end function}
    for each choice in [0,2,2,1]
        action.choice = choice
        m.player.state = "paused"
        m.top.focused = false
        m.player.focused = false
        jumpReplay(action)
        if not m.top.focused or m.jumpTimer.control <> "start" then return
        m.player.position = m.player.seek
        m.player.state = "buffering"
        playerChanged()
        if m.player.focused then return
        m.player.state = "playing"
        playerChanged()
        if not m.player.focused or m.jumpTimer.control <> "stop" then return
    end for
    if m.player.position <> 74700 then return
    m.player.state = "paused"
    jumpReplay(action)
    m.player.focused = false
    restoreJumpFocus()
    if not m.player.focused then return
    jumpReplay(action)
    m.player.focused = false
    if not onKeyEvent("back",true) then return
    restoreJumpFocus()
    if m.player.focused or m.player.visible or not m.grid.focused then return
    print "Replay focus tests passed"
end sub
