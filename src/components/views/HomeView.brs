sub init()
    m.zone = "tiles" ' "tiles" or "recents"
    m.tileIndex = 0
    m.tileRoutes = ["live", "vod", "series", "favorites"]
    m.recentsRaw = []

    m.tBorders = [
        m.top.findNode("tBorder0"),
        m.top.findNode("tBorder1"),
        m.top.findNode("tBorder2"),
        m.top.findNode("tBorder3")
    ]
    m.tBgs = [
        m.top.findNode("tBg0"),
        m.top.findNode("tBg1"),
        m.top.findNode("tBg2"),
        m.top.findNode("tBg3")
    ]

    m.welcomeTitle = m.top.findNode("welcomeTitle")
    m.serverSub = m.top.findNode("serverSub")
    m.accountMeta = m.top.findNode("accountMeta")
    m.statConns = m.top.findNode("statConns")
    m.statFavs = m.top.findNode("statFavs")
    m.recentsGrid = m.top.findNode("recentsGrid")
    m.emptyRecents = m.top.findNode("emptyRecents")

    m.recentsGrid.ObserveField("itemSelected", "onRecentSelected")
    m.top.ObserveField("focusedChild", "onViewFocusChanged")
    updateTileFocus()
end sub

sub onViewFocusChanged()
    updateTileFocus()
end sub

sub focusView()
    m.zone = "tiles"
    m.top.setFocus(true)
    updateTileFocus()
end sub

sub onAccountInfoChange()
    info = m.top.accountInfo
    if info = invalid then return

    user = DW_ToSafeString(info.username, "Usuario")
    url = DW_ToSafeString(info.serverUrl, "")
    status = DW_ToSafeString(info.status, "Activo")
    exp = DW_ToSafeString(info.expDate, "Sin vencimiento")
    fmt = UCase(DW_ToSafeString(info.liveFormat, "m3u8"))
    activeC = DW_ToSafeString(info.activeCons, "0")
    maxC = DW_ToSafeString(info.maxConnections, "1")

    m.welcomeTitle.text = "Hola, " + user
    m.serverSub.text = "Servidor Xtream: " + url
    m.accountMeta.text = "Estado: " + status + "   |   Vencimiento: " + exp + "   |   TV en Vivo: " + fmt
    m.statConns.text = activeC + " / " + maxC
end sub

sub onStatsChange()
    m.statFavs.text = m.top.favoritesCount.ToStr().Trim() + " Favoritos"
end sub

sub onRecentsChange()
    arr = m.top.recentsData
    if arr = invalid or type(arr) <> "roArray"
        arr = []
    end if
    m.recentsRaw = arr

    root = CreateObject("roSGNode", "ContentNode")
    for each entry in arr
        if entry <> invalid
            node = root.CreateChild("ContentNode")
            node.title = DW_ToSafeString(entry.title, "Sin titulo")
            node.HDPosterUrl = DW_ToSafeString(entry.icon, "")
            node.AddFields({
                mediaType: DW_ToSafeString(entry.mediaType, "live")
            })
        end if
    end for

    m.recentsGrid.content = root
    m.emptyRecents.visible = (arr.Count() = 0)
    m.recentsGrid.visible = (arr.Count() > 0)
end sub

sub onRecentSelected()
    idx = m.recentsGrid.itemSelected
    if idx >= 0 and idx < m.recentsRaw.Count()
        m.top.selectItem = m.recentsRaw[idx]
    end if
end sub

sub updateTileFocus()
    for i = 0 to 3
        if m.zone = "tiles" and m.top.hasFocus() and i = m.tileIndex
            m.tBorders[i].color = "#4FD1FFFF"
            m.tBgs[i].color = "#12A0E7DD"
        else
            m.tBorders[i].color = "#1B354CFF"
            m.tBgs[i].color = "#112436EB"
        end if
    end for
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if m.zone = "tiles"
        if key = "left"
            if m.tileIndex > 0
                m.tileIndex = m.tileIndex - 1
                updateTileFocus()
            else
                updateTileFocus()
                m.top.exitLeft = true
            end if
            return true
        else if key = "right"
            if m.tileIndex < 3
                m.tileIndex = m.tileIndex + 1
                updateTileFocus()
            end if
            return true
        else if key = "down"
            if m.recentsRaw.Count() > 0
                m.zone = "recents"
                updateTileFocus()
                m.recentsGrid.setFocus(true)
                return true
            end if
        else if key = "OK"
            m.top.navigateSection = m.tileRoutes[m.tileIndex]
            return true
        else if key = "back"
            m.top.exitLeft = true
            return true
        end if
    else if m.zone = "recents"
        if key = "up"
            if m.recentsGrid.itemFocused < 4
                m.zone = "tiles"
                m.top.setFocus(true)
                updateTileFocus()
                return true
            end if
        else if key = "left"
            if (m.recentsGrid.itemFocused mod 4) = 0
                m.top.exitLeft = true
                return true
            end if
        else if key = "back"
            m.zone = "tiles"
            m.top.setFocus(true)
            updateTileFocus()
            return true
        end if
    end if

    return false
end function
