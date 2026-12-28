sub init()
    m.video = m.top.findNode("video")
    m.osdGroup = m.top.findNode("osdGroup")
    m.osdClock = m.top.findNode("osdClock")
    m.osdThumb = m.top.findNode("osdThumb")
    m.modeBadgeBg = m.top.findNode("modeBadgeBg")
    m.modeBadgeText = m.top.findNode("modeBadgeText")
    m.formatBadge = m.top.findNode("formatBadge")
    m.osdStateLabel = m.top.findNode("osdStateLabel")
    m.osdTitle = m.top.findNode("osdTitle")
    m.osdSubtitle = m.top.findNode("osdSubtitle")
    m.osdHints = m.top.findNode("osdHints")
    m.progressGroup = m.top.findNode("progressGroup")
    m.progressFill = m.top.findNode("progressFill")
    m.timeElapsed = m.top.findNode("timeElapsed")
    m.timeTotal = m.top.findNode("timeTotal")
    m.bufferingGroup = m.top.findNode("bufferingGroup")
    m.bufferingLabel = m.top.findNode("bufferingLabel")
    m.errorGroup = m.top.findNode("errorGroup")
    m.errorDetail = m.top.findNode("errorDetail")
    m.osdTimer = m.top.findNode("osdTimer")
    m.progressTimer = m.top.findNode("progressTimer")

    m.config = invalid
    m.isLive = false
    m.isPaused = false
    m.channels = []
    m.channelIndex = 0
    m.liveFormat = "m3u8"
    m.triedFallback = false
    m.currentStreamId = ""

    m.video.ObserveField("state", "onVideoStateChange")
    m.osdTimer.ObserveField("fire", "onOsdTimerFire")
    m.progressTimer.ObserveField("fire", "onProgressTick")
end sub

sub focusPlayer()
    m.top.setFocus(true)
end sub

sub stopPlayback()
    m.osdTimer.control = "stop"
    m.progressTimer.control = "stop"
    m.video.control = "stop"
    m.video.content = invalid
    m.errorGroup.visible = false
    m.bufferingGroup.visible = false
end sub

sub onPlayConfigChange()
    cfg = m.top.playConfig
    if cfg = invalid then return

    m.config = cfg
    m.isLive = (DW_ToSafeString(cfg.mediaType) = "live")
    m.triedFallback = false
    m.isPaused = false
    m.errorGroup.visible = false

    if m.isLive
        m.channels = cfg.channels
        if m.channels = invalid or type(m.channels) <> "roArray" then m.channels = []
        m.channelIndex = cfg.index
        if m.channelIndex = invalid then m.channelIndex = 0
        m.liveFormat = DW_ToSafeString(cfg.creds.liveFormat, "m3u8")
        playCurrentLiveChannel()
    else
        m.channels = []
        m.channelIndex = 0
        playVodOrEpisode(cfg)
    end if

    m.progressTimer.control = "start"
    m.top.setFocus(true)
end sub

sub playCurrentLiveChannel()
    if m.channels.Count() = 0 or m.channelIndex < 0 or m.channelIndex >= m.channels.Count()
        return
    end if

    ch = m.channels[m.channelIndex]
    m.currentStreamId = ch.id
    url = DW_BuildLiveStreamUrl(m.config.creds, ch.id, m.liveFormat)
    streamFmt = DW_GetStreamFormat(m.liveFormat, true)

    m.modeBadgeBg.color = "#16A34AFF"
    m.modeBadgeText.text = "EN VIVO"
    m.formatBadge.text = UCase(streamFmt) + "  (." + m.liveFormat + ")"
    m.osdTitle.text = "#" + DW_ToSafeString(ch.num, (m.channelIndex + 1).ToStr().Trim()) + "  " + DW_ToSafeString(ch.title, "Canal")
    m.osdSubtitle.text = "Cargando guia EPG..."
    m.progressGroup.visible = false
    m.osdHints.text = "OK: Info   |   ▲/▼: Cambiar canal   |   Play/Pause: Pausar   |   *: Alternar HLS/TS   |   Back: Salir"

    if DW_ToSafeString(ch.icon, "") <> ""
        m.osdThumb.uri = ch.icon
    else
        m.osdThumb.uri = "pkg:/images/placeholder_channel.png"
    end if

    startVideoNode(url, streamFmt, m.osdTitle.text, true)
    showOsd(true)

    m.top.channelChanged = ch
    m.top.requestEpg = ch.id
end sub

sub playVodOrEpisode(cfg as Object)
    ext = DW_ToSafeString(cfg.ext, "mp4")
    if cfg.mediaType = "episode"
        url = DW_BuildSeriesEpisodeUrl(cfg.creds, cfg.id, ext)
        m.modeBadgeBg.color = "#10B981FF"
        m.modeBadgeText.text = "SERIE"
    else
        url = DW_BuildVodStreamUrl(cfg.creds, cfg.id, ext)
        m.modeBadgeBg.color = "#7C3AEDFF"
        m.modeBadgeText.text = "PELICULA"
    end if

    streamFmt = DW_GetStreamFormat(ext, false)
    m.formatBadge.text = UCase(ext)
    m.osdTitle.text = DW_ToSafeString(cfg.title, "Reproduciendo")
    m.osdSubtitle.text = ""
    m.progressGroup.visible = true
    m.progressFill.width = 0
    m.timeElapsed.text = "00:00"
    m.timeTotal.text = "00:00"
    m.osdHints.text = "OK: Info   |   ◄/►: Retroceder/Adelantar 30s   |   Play/Pause: Pausar   |   Back: Salir"

    if DW_ToSafeString(cfg.icon, "") <> ""
        m.osdThumb.uri = cfg.icon
    else
        m.osdThumb.uri = "pkg:/images/placeholder_poster.png"
    end if

    startVideoNode(url, streamFmt, m.osdTitle.text, false)
    showOsd(true)
end sub

sub startVideoNode(url as String, streamFmt as String, title as String, isLive as Boolean)
    m.errorGroup.visible = false
    m.bufferingGroup.visible = true
    m.bufferingLabel.text = "Cargando transmision..."
    m.osdStateLabel.text = "CONECTANDO..."
    m.isPaused = false

    content = CreateObject("roSGNode", "ContentNode")
    content.url = url
    content.title = title
    content.streamFormat = streamFmt
    content.live = isLive

    if Left(LCase(url), 8) = "https://"
        content.HttpCertificatesFile = "common:/certs/ca-bundle.crt"
    end if

    m.video.control = "stop"
    m.video.content = content
    m.video.control = "play"
end sub

sub onVideoStateChange()
    st = m.video.state
    if st = "buffering"
        m.bufferingGroup.visible = true
        m.osdStateLabel.text = "CARGANDO..."
    else if st = "playing"
        m.bufferingGroup.visible = false
        m.errorGroup.visible = false
        m.isPaused = false
        m.osdStateLabel.text = "REPRODUCIENDO"
    else if st = "paused"
        m.bufferingGroup.visible = false
        m.isPaused = true
        m.osdStateLabel.text = "PAUSADO"
        showOsd(false)
    else if st = "finished"
        m.bufferingGroup.visible = false
        if not m.isLive
            m.osdStateLabel.text = "FINALIZADO"
            stopPlayback()
            m.top.closePlayer = true
        end if
    else if st = "error"
        m.bufferingGroup.visible = false
        ' Auto-fallback once on Live TV between m3u8 and ts
        if m.isLive and not m.triedFallback
            m.triedFallback = true
            if m.liveFormat = "m3u8"
                m.liveFormat = "ts"
            else
                m.liveFormat = "m3u8"
            end if
            m.bufferingGroup.visible = true
            m.bufferingLabel.text = "Probando formato alternativo (." + m.liveFormat + ")..."
            playCurrentLiveChannel()
            return
        end if

        m.osdStateLabel.text = "ERROR"
        errCode = DW_ToSafeString(m.video.errorCode, "")
        errMsg = DW_ToSafeString(m.video.errorMsg, "Error de conexion o formato no compatible con Roku.")
        m.errorDetail.text = errMsg + " (Codigo: " + errCode + ")"
        m.errorGroup.visible = true
        showOsd(false)
    end if
end sub

sub onEpgDataChange()
    if not m.isLive then return
    epg = m.top.epgData
    if epg = invalid then return
    if DW_ToSafeString(epg.streamId) <> m.currentStreamId then return

    listings = epg.listings
    if listings = invalid or type(listings) <> "roArray" or listings.Count() = 0
        m.osdSubtitle.text = "Sin informacion EPG disponible"
        return
    end if

    nowP = listings[0]
    lineText = "Ahora: " + DW_ToSafeString(nowP.title, "")
    if nowP.startTime <> "" and nowP.stopTime <> ""
        lineText = lineText + " (" + nowP.startTime + "-" + nowP.stopTime + ")"
    end if
    if listings.Count() > 1
        nextP = listings[1]
        lineText = lineText + "   |   Siguiente: " + DW_ToSafeString(nextP.title, "")
    end if
    m.osdSubtitle.text = lineText
end sub

sub showOsd(autoHide as Boolean)
    m.osdClock.text = DW_FormatClockNow()
    m.osdGroup.visible = true
    m.osdTimer.control = "stop"
    if autoHide
        m.osdTimer.control = "start"
    end if
end sub

sub onOsdTimerFire()
    if not m.isPaused and not m.errorGroup.visible
        m.osdGroup.visible = false
    end if
end sub

sub onProgressTick()
    m.osdClock.text = DW_FormatClockNow()
    if not m.isLive and m.video.duration > 0
        posSec = Int(m.video.position)
        durSec = Int(m.video.duration)
        m.timeElapsed.text = DW_FormatDuration(posSec)
        m.timeTotal.text = DW_FormatDuration(durSec)
        ratio = m.video.position / m.video.duration
        if ratio < 0 then ratio = 0
        if ratio > 1 then ratio = 1
        m.progressFill.width = Int(1320 * ratio)
    end if
end sub

sub zapChannel(delta as Integer)
    if not m.isLive or m.channels.Count() <= 1 then return
    nextIdx = m.channelIndex + delta
    if nextIdx < 0 then nextIdx = m.channels.Count() - 1
    if nextIdx >= m.channels.Count() then nextIdx = 0
    m.channelIndex = nextIdx
    m.triedFallback = false
    playCurrentLiveChannel()
end sub

sub seekVod(deltaSeconds as Integer)
    if m.isLive or m.video.duration <= 0 then return
    target = m.video.position + deltaSeconds
    if target < 0 then target = 0
    if target > m.video.duration - 2 then target = m.video.duration - 2
    m.video.seek = target
    showOsd(true)
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if key = "back"
        stopPlayback()
        m.top.closePlayer = true
        return true
    else if key = "OK"
        if m.errorGroup.visible
            m.triedFallback = false
            if m.isLive
                playCurrentLiveChannel()
            else
                playVodOrEpisode(m.config)
            end if
            return true
        end if
        if m.osdGroup.visible
            m.osdGroup.visible = false
            m.osdTimer.control = "stop"
        else
            showOsd(true)
        end if
        return true
    else if key = "play"
        if m.isPaused
            m.video.control = "resume"
            showOsd(true)
        else
            m.video.control = "pause"
            showOsd(false)
        end if
        return true
    else if key = "up" or key = "channelup"
        if m.isLive
            zapChannel(-1)
            return true
        end if
    else if key = "down" or key = "channeldown"
        if m.isLive
            zapChannel(1)
            return true
        end if
    else if key = "left" or key = "rewind"
        if m.isLive
            zapChannel(-1)
        else
            seekVod(-30)
        end if
        return true
    else if key = "right" or key = "fastforward"
        if m.isLive
            zapChannel(1)
        else
            seekVod(30)
        end if
        return true
    else if key = "options"
        if m.isLive
            if m.liveFormat = "m3u8"
                m.liveFormat = "ts"
            else
                m.liveFormat = "m3u8"
            end if
            m.triedFallback = true
            playCurrentLiveChannel()
            return true
        end if
    end if

    return true
end function
