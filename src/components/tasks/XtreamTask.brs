sub init()
    m.top.functionName = "executeRequest"
end sub

sub executeRequest()
    req = m.top.request
    if req = invalid or type(req) <> "roAssociativeArray"
        return
    end if

    reqId = DW_ToSafeString(req.id)
    action = DW_ToSafeString(req.action)
    serverUrl = DW_NormalizeServerUrl(DW_ToSafeString(req.serverUrl))
    username = DW_ToSafeString(req.username).Trim()
    password = DW_ToSafeString(req.password).Trim()

    if serverUrl = "" or username = ""
        m.top.response = {
            id: reqId
            action: action
            ok: false
            error: "Falta la URL del servidor o el usuario."
            data: invalid
        }
        return
    end if

    if action = "authenticate"
        handleAuthenticate(reqId, serverUrl, username, password)
    else if action = "get_live_categories"
        handleCategories(reqId, action, serverUrl, username, password, "Todos los canales")
    else if action = "get_vod_categories"
        handleCategories(reqId, action, serverUrl, username, password, "Todas las peliculas")
    else if action = "get_series_categories"
        handleCategories(reqId, action, serverUrl, username, password, "Todas las series")
    else if action = "get_live_streams"
        handleLiveStreams(reqId, serverUrl, username, password, DW_ToSafeString(req.categoryId))
    else if action = "get_vod_streams"
        handleVodStreams(reqId, serverUrl, username, password, DW_ToSafeString(req.categoryId))
    else if action = "get_series"
        handleSeriesList(reqId, serverUrl, username, password, DW_ToSafeString(req.categoryId))
    else if action = "get_vod_info"
        handleVodInfo(reqId, serverUrl, username, password, DW_ToSafeString(req.vodId))
    else if action = "get_series_info"
        handleSeriesInfo(reqId, serverUrl, username, password, DW_ToSafeString(req.seriesId))
    else if action = "get_short_epg"
        handleShortEpg(reqId, serverUrl, username, password, DW_ToSafeString(req.streamId))
    else if action = "search_all"
        handleSearchAll(reqId, serverUrl, username, password, DW_ToSafeString(req.query))
    else
        m.top.response = {
            id: reqId
            action: action
            ok: false
            error: "Accion no soportada: " + action
            data: invalid
        }
    end if
end sub

function fetchJson(url as String, timeoutMs = 15000 as Integer) as Object
    xfer = CreateObject("roUrlTransfer")
    port = CreateObject("roMessagePort")
    xfer.SetMessagePort(port)
    xfer.SetUrl(url)
    xfer.EnableEncodings(true)
    xfer.RetainBodyOnError(true)
    xfer.AddHeader("User-Agent", "DWxtream-Roku/1.0")
    xfer.AddHeader("Accept", "application/json, */*")

    if Left(LCase(url), 8) = "https://"
        xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
        xfer.InitClientCertificates()
    end if

    if not xfer.AsyncGetToString()
        return { ok: false, error: "No se pudo iniciar la conexion con el servidor.", data: invalid }
    end if

    msg = wait(timeoutMs, port)
    if msg = invalid
        xfer.AsyncCancel()
        return { ok: false, error: "Tiempo de espera agotado al conectar con el servidor.", data: invalid }
    end if

    if type(msg) <> "roUrlEvent"
        return { ok: false, error: "Respuesta inesperada de red.", data: invalid }
    end if

    code = msg.GetResponseCode()
    body = msg.GetString()
    if code < 200 or code >= 300
        errMsg = "Error HTTP " + code.ToStr().Trim()
        if code < 0
            errMsg = "No se pudo conectar al servidor (" + msg.GetFailureReason() + "). Verifica IP, puerto y red Wi-Fi."
        else if code = 401 or code = 403
            errMsg = "Acceso denegado (HTTP " + code.ToStr().Trim() + "). Revisa usuario y contrasena."
        else if code = 404
            errMsg = "No se encontro player_api.php en esa URL (HTTP 404)."
        end if
        return { ok: false, error: errMsg, data: invalid }
    end if

    if body = invalid or body.Trim() = ""
        return { ok: false, error: "El servidor devolvio una respuesta vacia.", data: invalid }
    end if

    parsed = ParseJson(body)
    if parsed = invalid
        return { ok: false, error: "La respuesta del servidor no es JSON valido de Xtream Codes.", data: invalid }
    end if

    return { ok: true, error: "", data: parsed }
end function

sub handleAuthenticate(reqId as String, serverUrl as String, username as String, password as String)
    url = DW_BuildApiUrl(serverUrl, username, password)
    res = fetchJson(url, 12000)
    if not res.ok
        m.top.response = { id: reqId, action: "authenticate", ok: false, error: res.error, data: invalid }
        return
    end if

    payload = res.data
    if type(payload) <> "roAssociativeArray" or payload.user_info = invalid
        m.top.response = {
            id: reqId
            action: "authenticate"
            ok: false
            error: "El servidor no respondio con formato Xtream Codes (falta user_info)."
            data: invalid
        }
        return
    end if

    userInfo = payload.user_info
    authVal = DW_ToSafeString(userInfo.auth, "0")
    statusVal = LCase(DW_ToSafeString(userInfo.status, ""))

    if authVal <> "1" and statusVal <> "active"
        m.top.response = {
            id: reqId
            action: "authenticate"
            ok: false
            error: "Credenciales invalidas o cuenta inactiva (estado: " + DW_ToSafeString(userInfo.status, "rechazado") + ")."
            data: invalid
        }
        return
    end if

    serverInfo = {}
    if type(payload.server_info) = "roAssociativeArray"
        serverInfo = payload.server_info
    end if

    m.top.response = {
        id: reqId
        action: "authenticate"
        ok: true
        error: ""
        data: {
            userInfo: {
                username: DW_ToSafeString(userInfo.username, username)
                status: DW_ToSafeString(userInfo.status, "Active")
                expDate: DW_FormatEpochDate(userInfo.exp_date)
                activeCons: DW_ToSafeString(userInfo.active_cons, "0")
                maxConnections: DW_ToSafeString(userInfo.max_connections, "1")
                isTrial: DW_ToSafeString(userInfo.is_trial, "0")
            }
            serverInfo: {
                url: DW_ToSafeString(serverInfo.url, serverUrl)
                port: DW_ToSafeString(serverInfo.port, "")
                protocol: DW_ToSafeString(serverInfo.server_protocol, "http")
                timezone: DW_ToSafeString(serverInfo.timezone, "")
            }
        }
    }
end sub

sub handleCategories(reqId as String, action as String, serverUrl as String, username as String, password as String, allLabel as String)
    url = DW_BuildApiUrl(serverUrl, username, password, "action=" + action)
    res = fetchJson(url, 15000)
    if not res.ok
        m.top.response = { id: reqId, action: action, ok: false, error: res.error, data: [] }
        return
    end if

    cats = [{ id: "ALL", name: allLabel }]
    if type(res.data) = "roArray"
        for each c in res.data
            if type(c) = "roAssociativeArray"
                cid = DW_ToSafeString(c.category_id)
                cname = DW_ToSafeString(c.category_name, "Sin categoria")
                if cid <> ""
                    cats.Push({ id: cid, name: cname })
                end if
            end if
        end for
    end if

    m.top.response = { id: reqId, action: action, ok: true, error: "", data: cats }
end sub

sub handleLiveStreams(reqId as String, serverUrl as String, username as String, password as String, categoryId as String)
    extra = "action=get_live_streams"
    if categoryId <> "" and categoryId <> "ALL"
        extra = extra + "&category_id=" + DW_UrlEscape(categoryId)
    end if

    url = DW_BuildApiUrl(serverUrl, username, password, extra)
    res = fetchJson(url, 20000)
    if not res.ok
        m.top.response = { id: reqId, action: "get_live_streams", ok: false, error: res.error, data: [] }
        return
    end if

    items = []
    maxItems = 800
    if type(res.data) = "roArray"
        idx = 1
        for each s in res.data
            if type(s) = "roAssociativeArray"
                sid = DW_ToSafeString(s.stream_id)
                if sid <> ""
                    numStr = DW_ToSafeString(s.num, idx.ToStr().Trim())
                    items.Push({
                        id: sid
                        mediaType: "live"
                        num: numStr
                        title: DW_ToSafeString(s.name, "Canal " + numStr)
                        icon: DW_ToSafeString(s.stream_icon, "")
                        categoryId: DW_ToSafeString(s.category_id, categoryId)
                        epgChannelId: DW_ToSafeString(s.epg_channel_id, "")
                        ext: "m3u8"
                        rating: ""
                    })
                    idx = idx + 1
                    if items.Count() >= maxItems then exit for
                end if
            end if
        end for
    end if

    m.top.response = { id: reqId, action: "get_live_streams", ok: true, error: "", data: items }
end sub

sub handleVodStreams(reqId as String, serverUrl as String, username as String, password as String, categoryId as String)
    extra = "action=get_vod_streams"
    if categoryId <> "" and categoryId <> "ALL"
        extra = extra + "&category_id=" + DW_UrlEscape(categoryId)
    end if

    url = DW_BuildApiUrl(serverUrl, username, password, extra)
    res = fetchJson(url, 20000)
    if not res.ok
        m.top.response = { id: reqId, action: "get_vod_streams", ok: false, error: res.error, data: [] }
        return
    end if

    items = []
    maxItems = 600
    if type(res.data) = "roArray"
        for each v in res.data
            if type(v) = "roAssociativeArray"
                sid = DW_ToSafeString(v.stream_id)
                if sid <> ""
                    ratingStr = DW_ToSafeString(v.rating, "")
                    if ratingStr = "0" then ratingStr = ""
                    items.Push({
                        id: sid
                        mediaType: "vod"
                        title: DW_ToSafeString(v.name, "Pelicula")
                        icon: DW_ToSafeString(v.stream_icon, "")
                        categoryId: DW_ToSafeString(v.category_id, categoryId)
                        ext: DW_ToSafeString(v.container_extension, "mp4")
                        rating: ratingStr
                        added: DW_ToSafeString(v.added, "")
                    })
                    if items.Count() >= maxItems then exit for
                end if
            end if
        end for
    end if

    m.top.response = { id: reqId, action: "get_vod_streams", ok: true, error: "", data: items }
end sub

sub handleSeriesList(reqId as String, serverUrl as String, username as String, password as String, categoryId as String)
    extra = "action=get_series"
    if categoryId <> "" and categoryId <> "ALL"
        extra = extra + "&category_id=" + DW_UrlEscape(categoryId)
    end if

    url = DW_BuildApiUrl(serverUrl, username, password, extra)
    res = fetchJson(url, 20000)
    if not res.ok
        m.top.response = { id: reqId, action: "get_series", ok: false, error: res.error, data: [] }
        return
    end if

    items = []
    maxItems = 600
    if type(res.data) = "roArray"
        for each s in res.data
            if type(s) = "roAssociativeArray"
                sid = DW_ToSafeString(s.series_id)
                if sid <> ""
                    ratingStr = DW_ToSafeString(s.rating, "")
                    if ratingStr = "0" then ratingStr = ""
                    items.Push({
                        id: sid
                        mediaType: "series"
                        title: DW_ToSafeString(s.name, "Serie")
                        icon: DW_ToSafeString(s.cover, "")
                        categoryId: DW_ToSafeString(s.category_id, categoryId)
                        ext: "mp4"
                        rating: ratingStr
                        plot: DW_ToSafeString(s.plot, "")
                        genre: DW_ToSafeString(s.genre, "")
                        releaseDate: DW_ToSafeString(s.releaseDate, "")
                    })
                    if items.Count() >= maxItems then exit for
                end if
            end if
        end for
    end if

    m.top.response = { id: reqId, action: "get_series", ok: true, error: "", data: items }
end sub

sub handleVodInfo(reqId as String, serverUrl as String, username as String, password as String, vodId as String)
    url = DW_BuildApiUrl(serverUrl, username, password, "action=get_vod_info&vod_id=" + DW_UrlEscape(vodId))
    res = fetchJson(url, 15000)
    if not res.ok
        m.top.response = { id: reqId, action: "get_vod_info", ok: false, error: res.error, data: invalid }
        return
    end if

    info = {}
    movieData = {}
    if type(res.data) = "roAssociativeArray"
        if type(res.data.info) = "roAssociativeArray" then info = res.data.info
        if type(res.data.movie_data) = "roAssociativeArray" then movieData = res.data.movie_data
    end if

    backdrop = ""
    if info.backdrop_path <> invalid
        if type(info.backdrop_path) = "roArray" and info.backdrop_path.Count() > 0
            backdrop = DW_ToSafeString(info.backdrop_path[0], "")
        else
            backdrop = DW_ToSafeString(info.backdrop_path, "")
        end if
    end if

    poster = DW_ToSafeString(info.movie_image, DW_ToSafeString(info.cover_big, ""))
    ext = DW_ToSafeString(movieData.container_extension, "mp4")

    m.top.response = {
        id: reqId
        action: "get_vod_info"
        ok: true
        error: ""
        data: {
            id: vodId
            title: DW_ToSafeString(movieData.name, DW_ToSafeString(info.name, "Pelicula"))
            plot: DW_ToSafeString(info.plot, DW_ToSafeString(info.description, "Sin sinopsis disponible."))
            cast: DW_ToSafeString(info.cast, "")
            director: DW_ToSafeString(info.director, "")
            genre: DW_ToSafeString(info.genre, "")
            releaseDate: DW_ToSafeString(info.releasedate, DW_ToSafeString(info.releaseDate, ""))
            duration: DW_ToSafeString(info.duration, "")
            rating: DW_ToSafeString(info.rating, "")
            poster: poster
            backdrop: backdrop
            ext: ext
        }
    }
end sub

sub handleSeriesInfo(reqId as String, serverUrl as String, username as String, password as String, seriesId as String)
    url = DW_BuildApiUrl(serverUrl, username, password, "action=get_series_info&series_id=" + DW_UrlEscape(seriesId))
    res = fetchJson(url, 18000)
    if not res.ok
        m.top.response = { id: reqId, action: "get_series_info", ok: false, error: res.error, data: invalid }
        return
    end if

    info = {}
    rawEpisodes = {}
    if type(res.data) = "roAssociativeArray"
        if type(res.data.info) = "roAssociativeArray" then info = res.data.info
        if type(res.data.episodes) = "roAssociativeArray" then rawEpisodes = res.data.episodes
    end if

    backdrop = ""
    if info.backdrop_path <> invalid
        if type(info.backdrop_path) = "roArray" and info.backdrop_path.Count() > 0
            backdrop = DW_ToSafeString(info.backdrop_path[0], "")
        else
            backdrop = DW_ToSafeString(info.backdrop_path, "")
        end if
    end if

    ' Sort season keys numerically
    seasonKeys = rawEpisodes.Keys()
    seasonNums = []
    for each k in seasonKeys
        seasonNums.Push({ key: k, num: Int(Val(k)) })
    end for
    seasonNums.SortBy("num")

    seasons = []
    for each sk in seasonNums
        epListRaw = rawEpisodes[sk.key]
        if type(epListRaw) = "roArray" and epListRaw.Count() > 0
            eps = []
            for each ep in epListRaw
                if type(ep) = "roAssociativeArray"
                    epId = DW_ToSafeString(ep.id)
                    if epId <> ""
                        epInfo = {}
                        if type(ep.info) = "roAssociativeArray" then epInfo = ep.info
                        eps.Push({
                            id: epId
                            episodeNum: DW_ToSafeString(ep.episode_num, "")
                            seasonNum: sk.key
                            title: DW_ToSafeString(ep.title, "Episodio " + DW_ToSafeString(ep.episode_num, ""))
                            ext: DW_ToSafeString(ep.container_extension, "mp4")
                            duration: DW_ToSafeString(epInfo.duration, "")
                            plot: DW_ToSafeString(epInfo.plot, "")
                            icon: DW_ToSafeString(epInfo.movie_image, DW_ToSafeString(info.cover, ""))
                        })
                    end if
                end if
            end for
            if eps.Count() > 0
                seasons.Push({
                    seasonNum: sk.key
                    name: "Temporada " + sk.key
                    episodes: eps
                })
            end if
        end if
    end for

    m.top.response = {
        id: reqId
        action: "get_series_info"
        ok: true
        error: ""
        data: {
            id: seriesId
            title: DW_ToSafeString(info.name, "Serie")
            plot: DW_ToSafeString(info.plot, "Sin sinopsis disponible.")
            cast: DW_ToSafeString(info.cast, "")
            director: DW_ToSafeString(info.director, "")
            genre: DW_ToSafeString(info.genre, "")
            releaseDate: DW_ToSafeString(info.releaseDate, "")
            rating: DW_ToSafeString(info.rating, "")
            poster: DW_ToSafeString(info.cover, "")
            backdrop: backdrop
            seasons: seasons
        }
    }
end sub

sub handleShortEpg(reqId as String, serverUrl as String, username as String, password as String, streamId as String)
    url = DW_BuildApiUrl(serverUrl, username, password, "action=get_short_epg&stream_id=" + DW_UrlEscape(streamId) + "&limit=4")
    res = fetchJson(url, 8000)
    if not res.ok
        m.top.response = { id: reqId, action: "get_short_epg", ok: false, error: res.error, data: { streamId: streamId, listings: [] } }
        return
    end if

    listings = []
    if type(res.data) = "roAssociativeArray" and type(res.data.epg_listings) = "roArray"
        for each item in res.data.epg_listings
            if type(item) = "roAssociativeArray"
                rawTitle = DW_ToSafeString(item.title, "")
                rawDesc = DW_ToSafeString(item.description, "")
                startTime = DW_FormatEpochTime(item.start_timestamp)
                stopTime = DW_FormatEpochTime(item.stop_timestamp)
                if startTime = ""
                    startRaw = DW_ToSafeString(item.start, "")
                    if Len(startRaw) >= 16 then startTime = Mid(startRaw, 12, 5)
                end if
                if stopTime = ""
                    stopRaw = DW_ToSafeString(item["end"], "")
                    if Len(stopRaw) >= 16 then stopTime = Mid(stopRaw, 12, 5)
                end if

                listings.Push({
                    title: DW_DecodeBase64(rawTitle)
                    description: DW_DecodeBase64(rawDesc)
                    startTime: startTime
                    stopTime: stopTime
                })
            end if
        end for
    end if

    m.top.response = {
        id: reqId
        action: "get_short_epg"
        ok: true
        error: ""
        data: { streamId: streamId, listings: listings }
    }
end sub

sub handleSearchAll(reqId as String, serverUrl as String, username as String, password as String, query as String)
    q = LCase(query.Trim())
    if q = ""
        m.top.response = { id: reqId, action: "search_all", ok: true, error: "", data: [] }
        return
    end if

    results = []

    ' Search Live
    liveRes = fetchJson(DW_BuildApiUrl(serverUrl, username, password, "action=get_live_streams"), 15000)
    if liveRes.ok and type(liveRes.data) = "roArray"
        count = 0
        for each s in liveRes.data
            if type(s) = "roAssociativeArray"
                nm = DW_ToSafeString(s.name, "")
                if Instr(1, LCase(nm), q) > 0
                    results.Push({
                        id: DW_ToSafeString(s.stream_id)
                        mediaType: "live"
                        title: nm
                        subtitle: "TV en Vivo"
                        icon: DW_ToSafeString(s.stream_icon, "")
                        ext: "m3u8"
                        rating: ""
                        categoryId: DW_ToSafeString(s.category_id, "")
                    })
                    count = count + 1
                    if count >= 25 then exit for
                end if
            end if
        end for
    end if

    ' Search VOD
    vodRes = fetchJson(DW_BuildApiUrl(serverUrl, username, password, "action=get_vod_streams"), 15000)
    if vodRes.ok and type(vodRes.data) = "roArray"
        count = 0
        for each v in vodRes.data
            if type(v) = "roAssociativeArray"
                nm = DW_ToSafeString(v.name, "")
                if Instr(1, LCase(nm), q) > 0
                    results.Push({
                        id: DW_ToSafeString(v.stream_id)
                        mediaType: "vod"
                        title: nm
                        subtitle: "Pelicula"
                        icon: DW_ToSafeString(v.stream_icon, "")
                        ext: DW_ToSafeString(v.container_extension, "mp4")
                        rating: DW_ToSafeString(v.rating, "")
                        categoryId: DW_ToSafeString(v.category_id, "")
                    })
                    count = count + 1
                    if count >= 25 then exit for
                end if
            end if
        end for
    end if

    ' Search Series
    serRes = fetchJson(DW_BuildApiUrl(serverUrl, username, password, "action=get_series"), 15000)
    if serRes.ok and type(serRes.data) = "roArray"
        count = 0
        for each sr in serRes.data
            if type(sr) = "roAssociativeArray"
                nm = DW_ToSafeString(sr.name, "")
                if Instr(1, LCase(nm), q) > 0
                    results.Push({
                        id: DW_ToSafeString(sr.series_id)
                        mediaType: "series"
                        title: nm
                        subtitle: "Serie"
                        icon: DW_ToSafeString(sr.cover, "")
                        ext: "mp4"
                        rating: DW_ToSafeString(sr.rating, "")
                        categoryId: DW_ToSafeString(sr.category_id, "")
                    })
                    count = count + 1
                    if count >= 25 then exit for
                end if
            end if
        end for
    end if

    m.top.response = {
        id: reqId
        action: "search_all"
        ok: true
        error: ""
        data: results
    }
end sub
