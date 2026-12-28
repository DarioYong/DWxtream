sub init()
    m.creds = invalid
    m.accountInfo = invalid
    m.activeSection = "home"
    m.previousSection = "home"
    m.isDetailOpen = false
    m.isPlayerOpen = false
    m.isLoginOpen = false
    m.reqCounter = 0
    m.activeTasks = {}
    m.keyboardTarget = "" ' "login" or "search"
    m.keyboardField = ""
    m.dialogAction = ""   ' "exit" or "logout"

    ' In-memory caches per session
    m.liveCatsLoaded = false
    m.vodCatsLoaded = false
    m.seriesCatsLoaded = false
    m.liveCache = {}
    m.vodCache = {}
    m.seriesCache = {}

    m.sidebarItems = [
        { id: "home", title: "Inicio", icon: "pkg:/images/icon_home.png" },
        { id: "live", title: "TV en Vivo", icon: "pkg:/images/icon_live.png" },
        { id: "vod", title: "Peliculas", icon: "pkg:/images/icon_movies.png" },
        { id: "series", title: "Series", icon: "pkg:/images/icon_series.png" },
        { id: "favorites", title: "Favoritos", icon: "pkg:/images/icon_favorites.png" },
        { id: "search", title: "Buscar", icon: "pkg:/images/icon_search.png" },
        { id: "settings", title: "Ajustes", icon: "pkg:/images/icon_settings.png" }
    ]

    ' Node references
    m.appShell = m.top.findNode("appShell")
    m.sectionHeader = m.top.findNode("sectionHeader")
    m.topUserLabel = m.top.findNode("topUserLabel")
    m.clockLabel = m.top.findNode("clockLabel")
    m.sidebarList = m.top.findNode("sidebarList")
    m.footerHints = m.top.findNode("footerHints")

    m.homeView = m.top.findNode("homeView")
    m.liveView = m.top.findNode("liveView")
    m.vodView = m.top.findNode("vodView")
    m.seriesView = m.top.findNode("seriesView")
    m.favoritesView = m.top.findNode("favoritesView")
    m.searchView = m.top.findNode("searchView")
    m.settingsView = m.top.findNode("settingsView")
    m.detailView = m.top.findNode("detailView")
    m.loginView = m.top.findNode("loginView")
    m.playerView = m.top.findNode("playerView")

    m.toastGroup = m.top.findNode("toastGroup")
    m.toastLabel = m.top.findNode("toastLabel")
    m.clockTimer = m.top.findNode("clockTimer")
    m.toastTimer = m.top.findNode("toastTimer")

    setupSidebar()
    setupObservers()

    m.clockLabel.text = DW_FormatClockNow()
    m.clockTimer.control = "start"

    ' Check saved credentials
    saved = DW_LoadCredentials()
    if saved <> invalid
        m.creds = saved
        openLoginScreen(false, true)
        authenticateWithServer(saved)
    else
        openLoginScreen(false, false)
    end if
end sub

sub setupSidebar()
    root = CreateObject("roSGNode", "ContentNode")
    for i = 0 to m.sidebarItems.Count() - 1
        it = m.sidebarItems[i]
        node = root.CreateChild("ContentNode")
        node.title = it.title
        node.HDPosterUrl = it.icon
        node.AddFields({ isActive: (it.id = m.activeSection) })
    end for
    m.sidebarList.content = root
end sub

sub setupObservers()
    m.clockTimer.ObserveField("fire", "onClockTick")
    m.toastTimer.ObserveField("fire", "onToastHide")

    m.sidebarList.ObserveField("itemSelected", "onSidebarSelected")

    ' LoginView
    m.loginView.ObserveField("submitCredentials", "onLoginSubmit")
    m.loginView.ObserveField("cancelRequested", "onLoginCancel")
    m.loginView.ObserveField("openKeyboard", "onLoginOpenKeyboard")

    ' HomeView
    m.homeView.ObserveField("navigateSection", "onHomeNavigate")
    m.homeView.ObserveField("selectItem", "onSelectGenericItem")
    m.homeView.ObserveField("exitLeft", "onFocusSidebar")

    ' LiveTVView
    m.liveView.ObserveField("categorySelected", "onLiveCategorySelected")
    m.liveView.ObserveField("requestEpg", "onRequestEpg")
    m.liveView.ObserveField("playChannel", "onPlayLiveChannel")
    m.liveView.ObserveField("toggleFavorite", "onToggleFavorite")
    m.liveView.ObserveField("exitLeft", "onFocusSidebar")

    ' VOD CatalogView
    m.vodView.ObserveField("categorySelected", "onVodCategorySelected")
    m.vodView.ObserveField("itemChosen", "onSelectGenericItem")
    m.vodView.ObserveField("toggleFavorite", "onToggleFavorite")
    m.vodView.ObserveField("exitLeft", "onFocusSidebar")

    ' Series CatalogView
    m.seriesView.ObserveField("categorySelected", "onSeriesCategorySelected")
    m.seriesView.ObserveField("itemChosen", "onSelectGenericItem")
    m.seriesView.ObserveField("toggleFavorite", "onToggleFavorite")
    m.seriesView.ObserveField("exitLeft", "onFocusSidebar")

    ' DetailView
    m.detailView.ObserveField("playMedia", "onPlayDetailMedia")
    m.detailView.ObserveField("toggleFavorite", "onToggleFavorite")
    m.detailView.ObserveField("closeDetail", "onCloseDetail")

    ' FavoritesView
    m.favoritesView.ObserveField("selectItem", "onSelectGenericItem")
    m.favoritesView.ObserveField("toggleFavorite", "onToggleFavorite")
    m.favoritesView.ObserveField("exitLeft", "onFocusSidebar")

    ' SearchView
    m.searchView.ObserveField("openKeyboard", "onSearchOpenKeyboard")
    m.searchView.ObserveField("executeSearch", "onExecuteSearch")
    m.searchView.ObserveField("selectItem", "onSelectGenericItem")
    m.searchView.ObserveField("toggleFavorite", "onToggleFavorite")
    m.searchView.ObserveField("exitLeft", "onFocusSidebar")

    ' SettingsView
    m.settingsView.ObserveField("actionTriggered", "onSettingsAction")
    m.settingsView.ObserveField("exitLeft", "onFocusSidebar")

    ' PlayerView
    m.playerView.ObserveField("requestEpg", "onRequestEpg")
    m.playerView.ObserveField("channelChanged", "onPlayerChannelChanged")
    m.playerView.ObserveField("closePlayer", "onClosePlayer")
end sub

sub onClockTick()
    m.clockLabel.text = DW_FormatClockNow()
end sub

sub showToast(message as String)
    m.toastLabel.text = message
    m.toastGroup.visible = true
    m.toastTimer.control = "stop"
    m.toastTimer.control = "start"
end sub

sub onToastHide()
    m.toastGroup.visible = false
end sub

' --- XtreamTask Runner ---

sub runXtreamRequest(action as String, extraParams = invalid as Object)
    if m.creds = invalid then return
    m.reqCounter = m.reqCounter + 1
    reqId = action + "_" + m.reqCounter.ToStr().Trim()

    req = {
        id: reqId
        action: action
        serverUrl: m.creds.serverUrl
        username: m.creds.username
        password: m.creds.password
    }
    if extraParams <> invalid and type(extraParams) = "roAssociativeArray"
        for each k in extraParams.Keys()
            req[k] = extraParams[k]
        end for
    end if

    task = CreateObject("roSGNode", "XtreamTask")
    task.request = req
    task.ObserveField("response", "onXtreamResponse")
    m.activeTasks[reqId] = task
    task.control = "RUN"
end sub

sub onXtreamResponse(evt as Object)
    res = evt.GetData()
    if res = invalid or type(res) <> "roAssociativeArray" then return

    reqId = DW_ToSafeString(res.id)
    if m.activeTasks.DoesExist(reqId)
        m.activeTasks.Delete(reqId)
    end if

    action = DW_ToSafeString(res.action)

    if action = "authenticate"
        m.loginView.isLoading = false
        if res.ok
            DW_SaveCredentials(m.creds.serverUrl, m.creds.username, m.creds.password, m.creds.liveFormat)
            uInfo = res.data.userInfo
            m.accountInfo = {
                serverUrl: m.creds.serverUrl
                username: uInfo.username
                status: uInfo.status
                expDate: uInfo.expDate
                activeCons: uInfo.activeCons
                maxConnections: uInfo.maxConnections
                liveFormat: m.creds.liveFormat
            }
            enterMainShell()
        else
            m.loginView.errorMessage = DW_ToSafeString(res.error, "No se pudo conectar al servidor Xtream.")
            m.loginView.callFunc("focusView")
        end if

    else if action = "get_live_categories"
        if res.ok
            m.liveCatsLoaded = true
            m.liveView.categories = res.data
            if res.data.Count() > 0
                firstCatId = res.data[0].id
                loadLiveStreams(firstCatId)
            end if
        else
            m.liveView.isLoading = false
            showToast("Error cargando categorias TV: " + DW_ToSafeString(res.error))
        end if

    else if action = "get_live_streams"
        m.liveView.isLoading = false
        if res.ok
            if m.pendingLiveCatId <> invalid and m.pendingLiveCatId <> ""
                m.liveCache[m.pendingLiveCatId] = res.data
            end if
            m.liveView.channels = res.data
        else
            showToast("Error cargando canales: " + DW_ToSafeString(res.error))
        end if

    else if action = "get_vod_categories"
        if res.ok
            m.vodCatsLoaded = true
            m.vodView.categories = res.data
            if res.data.Count() > 0
                loadVodStreams(res.data[0].id)
            end if
        else
            m.vodView.isLoading = false
            showToast("Error cargando categorias VOD: " + DW_ToSafeString(res.error))
        end if

    else if action = "get_vod_streams"
        m.vodView.isLoading = false
        if res.ok
            if m.pendingVodCatId <> invalid and m.pendingVodCatId <> ""
                m.vodCache[m.pendingVodCatId] = res.data
            end if
            m.vodView.items = res.data
        else
            showToast("Error cargando peliculas: " + DW_ToSafeString(res.error))
        end if

    else if action = "get_series_categories"
        if res.ok
            m.seriesCatsLoaded = true
            m.seriesView.categories = res.data
            if res.data.Count() > 0
                loadSeriesList(res.data[0].id)
            end if
        else
            m.seriesView.isLoading = false
            showToast("Error cargando categorias Series: " + DW_ToSafeString(res.error))
        end if

    else if action = "get_series"
        m.seriesView.isLoading = false
        if res.ok
            if m.pendingSeriesCatId <> invalid and m.pendingSeriesCatId <> ""
                m.seriesCache[m.pendingSeriesCatId] = res.data
            end if
            m.seriesView.items = res.data
        else
            showToast("Error cargando series: " + DW_ToSafeString(res.error))
        end if

    else if action = "get_vod_info" or action = "get_series_info"
        m.detailView.isLoading = false
        if res.ok and res.data <> invalid
            m.detailView.detailData = res.data
        else
            showToast("No se pudieron cargar detalles adicionales.")
        end if

    else if action = "get_short_epg"
        if res.data <> invalid
            if m.isPlayerOpen
                m.playerView.epgData = res.data
            else
                m.liveView.epgData = res.data
            end if
        end if

    else if action = "search_all"
        m.searchView.isLoading = false
        if res.ok
            m.searchView.searchResults = res.data
        else
            m.searchView.searchResults = []
            showToast("Error en busqueda: " + DW_ToSafeString(res.error))
        end if
    end if
end sub

' --- Login & Session Management ---

sub openLoginScreen(allowCancel as Boolean, isAutoConnecting as Boolean)
    m.isLoginOpen = true
    m.appShell.visible = false
    m.playerView.visible = false
    m.loginView.visible = true
    m.loginView.allowCancel = allowCancel
    m.loginView.errorMessage = ""
    if m.creds <> invalid
        m.loginView.initialCredentials = m.creds
    end if
    m.loginView.isLoading = isAutoConnecting
    m.loginView.callFunc("focusView")
end sub

sub authenticateWithServer(creds as Object)
    m.creds = creds
    m.loginView.isLoading = true
    m.loginView.errorMessage = ""
    runXtreamRequest("authenticate")
end sub

sub onLoginSubmit()
    creds = m.loginView.submitCredentials
    if creds = invalid then return
    resetSessionCache()
    authenticateWithServer(creds)
end sub

sub onLoginCancel()
    m.isLoginOpen = false
    m.loginView.visible = false
    m.appShell.visible = true
    focusActiveView()
end sub

sub resetSessionCache()
    m.liveCatsLoaded = false
    m.vodCatsLoaded = false
    m.seriesCatsLoaded = false
    m.liveCache = {}
    m.vodCache = {}
    m.seriesCache = {}
end sub

sub enterMainShell()
    m.isLoginOpen = false
    m.loginView.visible = false
    m.appShell.visible = true

    m.topUserLabel.text = DW_ToSafeString(m.accountInfo.username, "") + "  •  Conectado"
    syncAccountAndStorageToViews()
    switchSection("home", true)
    showToast("Conectado a " + DW_ToSafeString(m.creds.serverUrl))
end sub

sub syncAccountAndStorageToViews()
    if m.accountInfo <> invalid
        m.homeView.accountInfo = m.accountInfo
        m.settingsView.accountInfo = m.accountInfo
    end if
    favs = DW_LoadFavorites()
    recents = DW_LoadRecents()
    m.homeView.favoritesCount = favs.Count()
    m.homeView.recentsData = recents
    m.favoritesView.favoritesData = favs
end sub

' --- Navigation & View Routing ---

sub onSidebarSelected()
    idx = m.sidebarList.itemSelected
    if idx < 0 or idx >= m.sidebarItems.Count() then return
    targetId = m.sidebarItems[idx].id
    switchSection(targetId, true)
end sub

sub onHomeNavigate()
    sec = m.homeView.navigateSection
    if sec <> ""
        switchSection(sec, true)
    end if
end sub

sub onFocusSidebar()
    m.sidebarList.setFocus(true)
end sub

sub switchSection(sectionId as String, moveFocusToView as Boolean)
    m.activeSection = sectionId
    m.isDetailOpen = false
    m.detailView.visible = false

    ' Update sidebar active highlight
    if m.sidebarList.content <> invalid
        for i = 0 to m.sidebarItems.Count() - 1
            child = m.sidebarList.content.GetChild(i)
            if child <> invalid and child.hasField("isActive")
                child.isActive = (m.sidebarItems[i].id = sectionId)
            end if
            if m.sidebarItems[i].id = sectionId
                m.sidebarList.jumpToItem = i
            end if
        end for
    end if

    m.homeView.visible = (sectionId = "home")
    m.liveView.visible = (sectionId = "live")
    m.vodView.visible = (sectionId = "vod")
    m.seriesView.visible = (sectionId = "series")
    m.favoritesView.visible = (sectionId = "favorites")
    m.searchView.visible = (sectionId = "search")
    m.settingsView.visible = (sectionId = "settings")

    if sectionId = "home"
        m.sectionHeader.text = "Inicio"
        m.footerHints.text = "OK: Abrir seccion   |   ◄: Menu Kodi   |   Back: Salir"
        syncAccountAndStorageToViews()
    else if sectionId = "live"
        m.sectionHeader.text = "TV en Vivo"
        m.footerHints.text = "OK: Reproducir canal   |   ◄/►: Categorias y Canales   |   *: Favorito   |   Back: Atras"
        if not m.liveCatsLoaded
            m.liveView.isLoading = true
            runXtreamRequest("get_live_categories")
        else
            m.liveView.callFunc("refreshFavorites")
        end if
    else if sectionId = "vod"
        m.sectionHeader.text = "Peliculas (VOD)"
        m.footerHints.text = "OK: Ver detalles   |   ◄/►: Categorias y Catalogo   |   *: Favorito   |   Back: Atras"
        if not m.vodCatsLoaded
            m.vodView.isLoading = true
            runXtreamRequest("get_vod_categories")
        else
            m.vodView.callFunc("refreshFavorites")
        end if
    else if sectionId = "series"
        m.sectionHeader.text = "Series"
        m.footerHints.text = "OK: Ver temporadas y episodios   |   ◄/►: Categorias y Series   |   *: Favorito   |   Back: Atras"
        if not m.seriesCatsLoaded
            m.seriesView.isLoading = true
            runXtreamRequest("get_series_categories")
        else
            m.seriesView.callFunc("refreshFavorites")
        end if
    else if sectionId = "favorites"
        m.sectionHeader.text = "Favoritos"
        m.footerHints.text = "OK: Abrir / Reproducir   |   *: Quitar de Favoritos   |   ◄: Menu Kodi"
        syncAccountAndStorageToViews()
    else if sectionId = "search"
        m.sectionHeader.text = "Buscar en Servidor"
        m.footerHints.text = "OK: Escribir busqueda / Abrir resultado   |   *: Favorito   |   ◄: Menu Kodi"
    else if sectionId = "settings"
        m.sectionHeader.text = "Ajustes y Cuenta"
        m.footerHints.text = "OK: Ejecutar opcion   |   ◄: Menu Kodi"
        syncAccountAndStorageToViews()
    end if

    if moveFocusToView
        focusActiveView()
    end if
end sub

sub focusActiveView()
    if m.isDetailOpen
        m.detailView.callFunc("focusView")
    else if m.activeSection = "home"
        m.homeView.callFunc("focusView")
    else if m.activeSection = "live"
        m.liveView.callFunc("focusView")
    else if m.activeSection = "vod"
        m.vodView.callFunc("focusView")
    else if m.activeSection = "series"
        m.seriesView.callFunc("focusView")
    else if m.activeSection = "favorites"
        m.favoritesView.callFunc("focusView")
    else if m.activeSection = "search"
        m.searchView.callFunc("focusView")
    else if m.activeSection = "settings"
        m.settingsView.callFunc("focusView")
    else
        m.sidebarList.setFocus(true)
    end if
end sub

' --- Category & Content Loading ---

sub onLiveCategorySelected()
    catId = m.liveView.categorySelected
    loadLiveStreams(catId)
end sub

sub loadLiveStreams(catId as String)
    m.pendingLiveCatId = catId
    if m.liveCache.DoesExist(catId)
        m.liveView.channels = m.liveCache[catId]
        return
    end if
    m.liveView.isLoading = true
    runXtreamRequest("get_live_streams", { categoryId: catId })
end sub

sub onVodCategorySelected()
    catId = m.vodView.categorySelected
    loadVodStreams(catId)
end sub

sub loadVodStreams(catId as String)
    m.pendingVodCatId = catId
    if m.vodCache.DoesExist(catId)
        m.vodView.items = m.vodCache[catId]
        return
    end if
    m.vodView.isLoading = true
    runXtreamRequest("get_vod_streams", { categoryId: catId })
end sub

sub onSeriesCategorySelected()
    catId = m.seriesView.categorySelected
    loadSeriesList(catId)
end sub

sub loadSeriesList(catId as String)
    m.pendingSeriesCatId = catId
    if m.seriesCache.DoesExist(catId)
        m.seriesView.items = m.seriesCache[catId]
        return
    end if
    m.seriesView.isLoading = true
    runXtreamRequest("get_series", { categoryId: catId })
end sub

sub onRequestEpg(evt as Object)
    streamId = DW_ToSafeString(evt.GetData())
    if streamId <> ""
        runXtreamRequest("get_short_epg", { streamId: streamId })
    end if
end sub

sub onExecuteSearch()
    q = m.searchView.executeSearch
    if q <> ""
        m.searchView.isLoading = true
        runXtreamRequest("search_all", { query: q })
    end if
end sub

' --- Generic Item Selection (Live / VOD / Series) ---

sub onSelectGenericItem(evt as Object)
    item = evt.GetData()
    if item = invalid then return

    mediaType = DW_ToSafeString(item.mediaType, "live")
    if mediaType = "live"
        ' Play directly as single-channel playlist
        openPlayer({
            mediaType: "live"
            channels: [item]
            index: 0
            creds: m.creds
        })
    else if mediaType = "vod"
        openDetailView(item)
        m.detailView.isLoading = true
        runXtreamRequest("get_vod_info", { vodId: item.id })
    else if mediaType = "series"
        openDetailView(item)
        m.detailView.isLoading = true
        runXtreamRequest("get_series_info", { seriesId: item.id })
    end if
end sub

sub openDetailView(item as Object)
    m.isDetailOpen = true
    m.homeView.visible = false
    m.liveView.visible = false
    m.vodView.visible = false
    m.seriesView.visible = false
    m.favoritesView.visible = false
    m.searchView.visible = false
    m.settingsView.visible = false

    m.detailView.visible = true
    m.detailView.baseItem = item
    m.sectionHeader.text = DW_ToSafeString(item.title, "Detalles")
    m.footerHints.text = "OK: Reproducir / Seleccionar   |   Back: Volver al catalogo"
end sub

sub onCloseDetail()
    m.isDetailOpen = false
    m.detailView.visible = false
    switchSection(m.activeSection, true)
end sub

' --- Playback ---

sub onPlayLiveChannel()
    payload = m.liveView.playChannel
    if payload = invalid then return
    openPlayer({
        mediaType: "live"
        channels: payload.channels
        index: payload.index
        creds: m.creds
    })
end sub

sub onPlayDetailMedia()
    media = m.detailView.playMedia
    if media = invalid then return
    if media.parentItem <> invalid
        DW_AddRecent(media.parentItem)
    end if
    openPlayer({
        mediaType: media.mediaType
        id: media.id
        title: media.title
        ext: media.ext
        icon: media.icon
        creds: m.creds
    })
end sub

sub openPlayer(playCfg as Object)
    m.isPlayerOpen = true
    m.appShell.visible = false
    m.playerView.visible = true
    m.playerView.playConfig = playCfg
    m.playerView.callFunc("focusPlayer")
end sub

sub onPlayerChannelChanged()
    ch = m.playerView.channelChanged
    if ch <> invalid
        DW_AddRecent(ch)
    end if
end sub

sub onClosePlayer()
    m.isPlayerOpen = false
    m.playerView.visible = false
    m.appShell.visible = true
    syncAccountAndStorageToViews()
    focusActiveView()
end sub

' --- Favorites & Settings ---

sub onToggleFavorite(evt as Object)
    item = evt.GetData()
    if item = invalid then return
    added = DW_ToggleFavorite(item)
    if added
        showToast("★ Agregado a Favoritos: " + DW_ToSafeString(item.title))
    else
        showToast("Quitado de Favoritos: " + DW_ToSafeString(item.title))
    end if
    syncAccountAndStorageToViews()
    m.liveView.callFunc("refreshFavorites")
    m.vodView.callFunc("refreshFavorites")
    m.seriesView.callFunc("refreshFavorites")
    if m.isDetailOpen
        m.detailView.callFunc("refreshFavoriteButton")
    end if
end sub

sub onSettingsAction()
    act = m.settingsView.actionTriggered
    if act = "edit_server"
        openLoginScreen(true, false)
    else if act = "toggle_format"
        if m.creds.liveFormat = "m3u8"
            m.creds.liveFormat = "ts"
            showToast("Formato TV en Vivo cambiado a MPEG-TS (.ts)")
        else
            m.creds.liveFormat = "m3u8"
            showToast("Formato TV en Vivo cambiado a HLS (.m3u8)")
        end if
        DW_SaveCredentials(m.creds.serverUrl, m.creds.username, m.creds.password, m.creds.liveFormat)
        m.accountInfo.liveFormat = m.creds.liveFormat
        syncAccountAndStorageToViews()
    else if act = "reload_all"
        resetSessionCache()
        showToast("Cache limpiado. Listas se recargaran desde tu servidor.")
    else if act = "clear_recents"
        DW_ClearRecents()
        syncAccountAndStorageToViews()
        showToast("Historial de vistos recientemente eliminado.")
    else if act = "logout"
        showConfirmDialog("logout", "Cerrar Sesion", "Se borraran la URL y credenciales guardadas en este Roku. Deseas continuar?")
    end if
end sub

' --- Roku StandardKeyboardDialog & StandardMessageDialog ---

sub onLoginOpenKeyboard()
    openStandardKeyboard("login", m.loginView.openKeyboard)
end sub

sub onSearchOpenKeyboard()
    openStandardKeyboard("search", m.searchView.openKeyboard)
end sub

sub openStandardKeyboard(target as String, cfg as Object)
    if cfg = invalid then return
    m.keyboardTarget = target
    m.keyboardField = DW_ToSafeString(cfg.fieldName)

    dlg = CreateObject("roSGNode", "StandardKeyboardDialog")
    dlg.title = DW_ToSafeString(cfg.title, "Escribir texto")
    dlg.text = DW_ToSafeString(cfg.text, "")
    dlg.buttons = ["Aceptar", "Cancelar"]
    if dlg.textEditBox <> invalid
        dlg.textEditBox.hintText = DW_ToSafeString(cfg.hint, "")
        if cfg.secure = true
            dlg.textEditBox.secureMode = true
        end if
    end if

    dlg.ObserveField("buttonSelected", "onKeyboardDialogButton")
    dlg.ObserveField("wasClosed", "onKeyboardDialogClosed")
    m.top.dialog = dlg
end sub

sub onKeyboardDialogButton()
    dlg = m.top.dialog
    if dlg = invalid then return
    btnIdx = dlg.buttonSelected
    enteredText = dlg.text
    m.top.dialog = invalid

    result = {
        fieldName: m.keyboardField
        text: enteredText
        accepted: (btnIdx = 0)
    }

    if m.keyboardTarget = "login"
        m.loginView.keyboardResult = result
    else if m.keyboardTarget = "search"
        m.searchView.keyboardResult = result
    end if
end sub

sub onKeyboardDialogClosed()
    if m.top.dialog = invalid then return
    if m.top.dialog.wasClosed
        m.top.dialog = invalid
        if m.keyboardTarget = "login"
            m.loginView.callFunc("focusView")
        else if m.keyboardTarget = "search"
            m.searchView.callFunc("focusView")
        end if
    end if
end sub

sub showConfirmDialog(actionId as String, title as String, msg as String)
    m.dialogAction = actionId
    dlg = CreateObject("roSGNode", "StandardMessageDialog")
    dlg.title = title
    dlg.message = [msg]
    dlg.buttons = ["Confirmar", "Cancelar"]
    dlg.ObserveField("buttonSelected", "onConfirmDialogButton")
    m.top.dialog = dlg
end sub

sub onConfirmDialogButton()
    dlg = m.top.dialog
    if dlg = invalid then return
    btnIdx = dlg.buttonSelected
    m.top.dialog = invalid

    if btnIdx = 0
        if m.dialogAction = "exit"
            m.top.exitApp = true
        else if m.dialogAction = "logout"
            DW_ClearCredentials()
            resetSessionCache()
            m.creds = invalid
            m.accountInfo = invalid
            openLoginScreen(false, false)
        end if
    else
        focusActiveView()
    end if
end sub

' --- Root Remote Key Handling ---

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if m.isPlayerOpen or m.isLoginOpen
        return false
    end if

    if m.sidebarList.hasFocus()
        if key = "right"
            idx = m.sidebarList.itemFocused
            if idx >= 0 and idx < m.sidebarItems.Count()
                targetId = m.sidebarItems[idx].id
                if targetId <> m.activeSection
                    switchSection(targetId, true)
                else
                    focusActiveView()
                end if
            else
                focusActiveView()
            end if
            return true
        else if key = "back"
            showConfirmDialog("exit", "Salir de DWxtream", "Deseas cerrar la aplicacion DWxtream?")
            return true
        end if
    end if

    return false
end function
