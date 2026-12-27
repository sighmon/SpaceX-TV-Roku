' Mock the control nodes to exercise remote navigation without Roku hardware.
sub Main()
    m.top = {findNode: function(id)
        return {}
    end function, setFocus: function(value)
        return true
    end function}
    m.media = {loadStatus:"ready"}
    m.viewer = {}
    m.details = {}
    m.hideDetails = {}
    m.controls = {}
    m.player = {visible:false}
    m.player.setFocus = m.top.setFocus
    m.grid = m.top
    m.status = {}
    m.hasJumpButtons = false
    photo = {kind:"photo",image:"image"}
    video = {kind:"video",image:"poster",url:"https://example.org/clip.mp4", backup:""}
    openViewer({title:"Example",parts:[photo,video]})
    if m.media.uri <> "image" or m.hideDetails.control <> "start" then return
    onKeyEvent("OK",true)
    if m.details.visible then return
    onKeyEvent("left",true)
    if m.index <> 1 or m.media.uri <> "poster" then return
    onKeyEvent("OK",true)
    if not m.player.visible then return
    onKeyEvent("back",true)
    if m.player.visible or not m.viewer.visible or m.index <> 1 then return
    onKeyEvent("right",true)
    if m.index <> 0 then return
    onKeyEvent("back",true)
    if m.viewer.visible then return
    print "Viewer tests passed"
end sub
