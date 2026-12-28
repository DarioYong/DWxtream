sub init()
    m.categoriesRaw = []
    m.channelsRaw = []
    m.activeCatIdx = 0
    m.zone = "categories" ' "categories" or "channels"
    m.pendingEpgStreamId = ""

    m.categoryList = m.top.findNode("categoryList")
    m.channelList = m.top.findNode("channelList")
    m.channelsHeader = m.top.findNode("channelsHeader")
    m.channelsEmpty = m.top.findNode("channelsEmpty")
    m.previewLogo = m.top.findNode("previewLogo")
    m.previewTitle = m.top.findNode("previewTitle")
    m.previewMeta = m.top.findNode("previewMeta")
    m.epgNowBadge = m.top.findNode("epgNowBadge")
    m.epgNowTitle = m.top.findNode("epgNowTitle")
    m.epgNowDesc = m.top.findNode("epgNowDesc")
    m.epgNextBadge = m.top.findNode("epgNextBadge")
    m.epgNextTitle = m.top.findNode("epgNextTitle")
    m.epgTimer = m.top.findNode("epgTimer")

    m.categoryList.ObserveField("itemSelected", "onCategorySelected")
    m.channelList.ObserveField("itemFocused", "onChannelFocused")
    m.channelList.ObserveField("itemSelected", "onChannelSelected")
    m.epgTimer.ObserveField("fire", "onEpgTimerFire")
end sub

sub focusView()
    if m.zone = "channels" and m.channelsRaw.Count() > 0
        m.channelList.setFocus(true)
    else
        m.zone = "categories"
        m.categoryList.setFocus(true)
    end if
end sub

sub onCategoriesChange()
    cats = m.top.categories
    if cats = invalid or type(cats) <> "roArray" then cats = []
    m.categoriesRaw = cats
    m.activeCatIdx = 0

    root = CreateObject("roSGNode", "ContentNode")
    for i = 0 to cats.Count() - 1
        c = cats[i]
        node = root.CreateChild("ContentNode")
        node.title = DW_ToSafeString(c.name, "Categoria")
        node.AddFields({ isSelected: (i = m.activeCatIdx) })
    end for
    m.categoryList.content = root
end sub

sub onCategorySelected()
    idx = m.categoryList.itemSelected
    if idx < 0 or idx >= m.categoriesRaw.Count() then return

    m.activeCatIdx = idx
    ' Update selected marker in category list
    if m.categoryList.content <> invalid
        for i = 0 to m.categoryList.content.GetChildCount() - 1
            child = m.categoryList.content.GetChild(i)
            if child <> invalid and child.hasField("isSelected")
                child.isSelected = (i = idx)
            end if
        end for
    end if

    cat = m.categoriesRaw[idx]
    m.channelsHeader.text = UCase(DW_ToSafeString(cat.name, "CANALES"))
    m.top.categorySelected = DW_ToSafeString(cat.id, "ALL")
end sub

sub onChannelsChange()
    items = m.top.channels
    if items = invalid or type(items) <> "roArray" then items = []
    m.channelsRaw = items

    buildChannelNodes()

    if items.Count() > 0
        m.channelsEmpty.visible = false
        m.channelList.visible = true
        m.channelsHeader.text = "CANALES (" + items.Count().ToStr().Trim() + ")"
        updatePreviewForIndex(0)
        if m.top.isInFocusChain()
            m.zone = "channels"
            m.channelList.setFocus(true)
        end if
    else
        m.channelsEmpty.visible = true
        m.channelList.visible = false
        m.channelsHeader.text = "CANALES (0)"
        clearPreview()
    end if
end sub

sub buildChannelNodes()
    favs = DW_LoadFavorites()
    favMap = {}
    for each f in favs
        if f <> invalid and f.mediaType = "live"
            favMap[f.id] = true
        end if
    end for

    root = CreateObject("roSGNode", "ContentNode")
    for each ch in m.channelsRaw
        node = root.CreateChild("ContentNode")
        node.title = DW_ToSafeString(ch.title, "Canal")
        node.HDPosterUrl = DW_ToSafeString(ch.icon, "")
        node.AddFields({
            num: DW_ToSafeString(ch.num, "")
            isFavorite: favMap.DoesExist(ch.id)
        })
    end for
    m.channelList.content = root
end sub

sub refreshFavorites()
    if m.channelList.content = invalid then return
    favs = DW_LoadFavorites()
    favMap = {}
    for each f in favs
        if f <> invalid and f.mediaType = "live"
            favMap[f.id] = true
        end if
    end for

    for i = 0 to m.channelsRaw.Count() - 1
        child = m.channelList.content.GetChild(i)
        if child <> invalid and child.hasField("isFavorite")
            child.isFavorite = favMap.DoesExist(m.channelsRaw[i].id)
        end if
    end for
    updatePreviewForIndex(m.channelList.itemFocused)
end sub

sub onLoadingChange()
    if m.top.isLoading
        m.channelsEmpty.visible = true
        m.channelsEmpty.text = "Cargando canales..."
    else
        m.channelsEmpty.text = "No hay canales en esta categoria."
        m.channelsEmpty.visible = (m.channelsRaw.Count() = 0)
    end if
end sub

sub onChannelFocused()
    idx = m.channelList.itemFocused
    updatePreviewForIndex(idx)
end sub

sub updatePreviewForIndex(idx as Integer)
    if idx < 0 or idx >= m.channelsRaw.Count()
        clearPreview()
        return
    end if

    ch = m.channelsRaw[idx]
    m.previewTitle.text = DW_ToSafeString(ch.title, "Canal")
    isFav = DW_IsFavorite("live", ch.id)
    favLabel = ""
    if isFav then favLabel = "   |   ★ Favorito"
    m.previewMeta.text = "Canal #" + DW_ToSafeString(ch.num, (idx + 1).ToStr().Trim()) + favLabel

    if ch.icon <> ""
        m.previewLogo.uri = ch.icon
    else
        m.previewLogo.uri = "pkg:/images/placeholder_channel.png"
    end if

    ' Reset EPG display and schedule debounced fetch
    m.epgNowBadge.text = "AHORA"
    m.epgNowTitle.text = "Consultando guia EPG..."
    m.epgNowDesc.text = ""
    m.epgNextBadge.text = "A CONTINUACION"
    m.epgNextTitle.text = "--"

    m.pendingEpgStreamId = ch.id
    m.epgTimer.control = "stop"
    m.epgTimer.control = "start"
end sub

sub clearPreview()
    m.previewTitle.text = "Selecciona un canal"
    m.previewMeta.text = ""
    m.previewLogo.uri = "pkg:/images/placeholder_channel.png"
    m.epgNowBadge.text = "AHORA"
    m.epgNowTitle.text = "Sin informacion EPG"
    m.epgNowDesc.text = ""
    m.epgNextBadge.text = "A CONTINUACION"
    m.epgNextTitle.text = "--"
end sub

sub onEpgTimerFire()
    if m.pendingEpgStreamId <> ""
        m.top.requestEpg = m.pendingEpgStreamId
    end if
end sub

sub onEpgDataChange()
    epg = m.top.epgData
    if epg = invalid then return
    if DW_ToSafeString(epg.streamId) <> m.pendingEpgStreamId then return

    listings = epg.listings
    if listings = invalid or type(listings) <> "roArray" or listings.Count() = 0
        m.epgNowBadge.text = "AHORA"
        m.epgNowTitle.text = "Sin guia EPG disponible"
        m.epgNowDesc.text = "El servidor Xtream no devolvio programacion para este canal."
        m.epgNextBadge.text = "A CONTINUACION"
        m.epgNextTitle.text = "--"
        return
    end if

    nowProg = listings[0]
    timeRange = ""
    if nowProg.startTime <> "" and nowProg.stopTime <> ""
        timeRange = "  (" + nowProg.startTime + " - " + nowProg.stopTime + ")"
    end if
    m.epgNowBadge.text = "AHORA" + timeRange
    m.epgNowTitle.text = DW_ToSafeString(nowProg.title, "Programa en vivo")
    m.epgNowDesc.text = DW_ToSafeString(nowProg.description, "")

    if listings.Count() > 1
        nextProg = listings[1]
        nRange = ""
        if nextProg.startTime <> ""
            nRange = "  (" + nextProg.startTime + ")"
        end if
        m.epgNextBadge.text = "A CONTINUACION" + nRange
        m.epgNextTitle.text = DW_ToSafeString(nextProg.title, "--")
    else
        m.epgNextBadge.text = "A CONTINUACION"
        m.epgNextTitle.text = "--"
    end if
end sub

sub onChannelSelected()
    idx = m.channelList.itemSelected
    if idx < 0 or idx >= m.channelsRaw.Count() then return

    m.top.playChannel = {
        channels: m.channelsRaw
        index: idx
    }
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if key = "left"
        if m.zone = "channels"
            m.zone = "categories"
            m.categoryList.setFocus(true)
            return true
        else
            m.top.exitLeft = true
            return true
        end if
    else if key = "right"
        if m.zone = "categories" and m.channelsRaw.Count() > 0
            m.zone = "channels"
            m.channelList.setFocus(true)
            return true
        end if
    else if key = "back"
        if m.zone = "channels"
            m.zone = "categories"
            m.categoryList.setFocus(true)
            return true
        else
            m.top.exitLeft = true
            return true
        end if
    else if key = "options"
        if m.zone = "channels"
            idx = m.channelList.itemFocused
            if idx >= 0 and idx < m.channelsRaw.Count()
                m.top.toggleFavorite = m.channelsRaw[idx]
                return true
            end if
        end if
    end if

    return false
end function
