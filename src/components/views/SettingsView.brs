sub init()
    m.focusIdx = 0
    m.actions = ["edit_server", "toggle_format", "reload_all", "clear_recents", "logout"]

    m.optBgs = [
        m.top.findNode("optBg0"),
        m.top.findNode("optBg1"),
        m.top.findNode("optBg2"),
        m.top.findNode("optBg3"),
        m.top.findNode("optBg4")
    ]
    m.optTitles = [
        m.top.findNode("optTitle0"),
        m.top.findNode("optTitle1"),
        m.top.findNode("optTitle2"),
        m.top.findNode("optTitle3"),
        m.top.findNode("optTitle4")
    ]
    m.optDescs = [
        m.top.findNode("optDesc0"),
        m.top.findNode("optDesc1"),
        m.top.findNode("optDesc2"),
        m.top.findNode("optDesc3"),
        m.top.findNode("optDesc4")
    ]

    m.infoUrl = m.top.findNode("infoUrl")
    m.infoUser = m.top.findNode("infoUser")
    m.infoStatus = m.top.findNode("infoStatus")
    m.infoExp = m.top.findNode("infoExp")
    m.infoConns = m.top.findNode("infoConns")
    m.infoFormat = m.top.findNode("infoFormat")

    m.top.ObserveField("focusedChild", "onViewFocusChanged")
    updateFocusVisual()
end sub

sub focusView()
    m.top.setFocus(true)
    updateFocusVisual()
end sub

sub onViewFocusChanged()
    updateFocusVisual()
end sub

sub onAccountInfoChange()
    info = m.top.accountInfo
    if info = invalid then return

    m.infoUrl.text = DW_ToSafeString(info.serverUrl, "--")
    m.infoUser.text = DW_ToSafeString(info.username, "--")
    m.infoStatus.text = DW_ToSafeString(info.status, "Activo")
    m.infoExp.text = DW_ToSafeString(info.expDate, "Sin vencimiento")
    m.infoConns.text = DW_ToSafeString(info.activeCons, "0") + " / " + DW_ToSafeString(info.maxConnections, "1")

    fmt = DW_ToSafeString(info.liveFormat, "m3u8")
    if fmt = "ts"
        m.infoFormat.text = "MPEG-TS (.ts)"
        m.optDescs[1].text = "Actual: MPEG-TS (.ts) - Presiona OK para cambiar a HLS (.m3u8)"
    else
        m.infoFormat.text = "HLS (.m3u8) - Recomendado"
        m.optDescs[1].text = "Actual: HLS (.m3u8) - Presiona OK para cambiar a MPEG-TS (.ts)"
    end if
end sub

sub updateFocusVisual()
    hasFoc = m.top.hasFocus()
    for i = 0 to 4
        if hasFoc and i = m.focusIdx
            if i = 4
                m.optBgs[i].color = "#C83232EE"
                m.optTitles[i].color = "#FFFFFFFF"
                m.optDescs[i].color = "#FFE4E4FF"
            else
                m.optBgs[i].color = "#12A0E7EE"
                m.optTitles[i].color = "#FFFFFFFF"
                m.optDescs[i].color = "#E6F4FFFF"
            end if
        else
            if i = 4
                m.optBgs[i].color = "#2A1620D9"
                m.optTitles[i].color = "#FF8A8AFF"
                m.optDescs[i].color = "#D69A9AFF"
            else
                m.optBgs[i].color = "#112232D9"
                m.optTitles[i].color = "#E6F0F8FF"
                m.optDescs[i].color = "#93B0C7FF"
            end if
        end if
    end for
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if key = "up"
        if m.focusIdx > 0
            m.focusIdx = m.focusIdx - 1
            updateFocusVisual()
        end if
        return true
    else if key = "down"
        if m.focusIdx < 4
            m.focusIdx = m.focusIdx + 1
            updateFocusVisual()
        end if
        return true
    else if key = "OK"
        m.top.actionTriggered = m.actions[m.focusIdx]
        return true
    else if key = "left" or key = "back"
        m.top.exitLeft = true
        return true
    end if

    return false
end function
