sub init()
    m.zone = "buttons" ' "buttons", "seasons", "episodes"
    m.btnIndex = 0     ' 0=Play, 1=Fav, 2=Back
    m.baseItem = invalid
    m.detail = invalid
    m.seasonsRaw = []
    m.activeSeasonIdx = 0

    m.backdrop = m.top.findNode("backdrop")
    m.poster = m.top.findNode("poster")
    m.titleLabel = m.top.findNode("titleLabel")
    m.plotLabel = m.top.findNode("plotLabel")
    m.castLabel = m.top.findNode("castLabel")
    m.metaRating = m.top.findNode("metaRating")
    m.metaGenre = m.top.findNode("metaGenre")
    m.metaDate = m.top.findNode("metaDate")
    m.metaDuration = m.top.findNode("metaDuration")
    m.metaDirector = m.top.findNode("metaDirector")

    m.playBorder = m.top.findNode("playBorder")
    m.playBg = m.top.findNode("playBg")
    m.playText = m.top.findNode("playText")
    m.favBorder = m.top.findNode("favBorder")
    m.favBg = m.top.findNode("favBg")
    m.favText = m.top.findNode("favText")
    m.backBorder = m.top.findNode("backBorder")
    m.backBg = m.top.findNode("backBg")

    m.seriesSection = m.top.findNode("seriesSection")
    m.seasonList = m.top.findNode("seasonList")
    m.episodeList = m.top.findNode("episodeList")
    m.episodesHeader = m.top.findNode("episodesHeader")
    m.loadingLabel = m.top.findNode("loadingLabel")

    m.seasonList.ObserveField("itemSelected", "onSeasonSelected")
    m.seasonList.ObserveField("itemFocused", "onSeasonFocused")
    m.episodeList.ObserveField("itemSelected", "onEpisodeSelected")
end sub

sub focusView()
    m.zone = "buttons"
    m.btnIndex = 0
    m.top.setFocus(true)
    updateButtonFocus()
end sub

sub onBaseItemChange()
    item = m.top.baseItem
    if item = invalid then return
    m.baseItem = item
    m.detail = invalid
    m.seasonsRaw = []
    m.activeSeasonIdx = 0

    m.titleLabel.text = DW_ToSafeString(item.title, "Sin titulo")
    m.plotLabel.text = DW_ToSafeString(item.plot, "Cargando informacion...")
    m.castLabel.text = ""
    m.metaRating.text = ""
    if DW_ToSafeString(item.rating, "") <> ""
        m.metaRating.text = "★ " + DW_ToSafeString(item.rating)
    end if
    m.metaGenre.text = DW_ToSafeString(item.genre, "")
    m.metaDate.text = ""
    m.metaDuration.text = ""
    m.metaDirector.text = ""

    if DW_ToSafeString(item.icon, "") <> ""
        m.poster.uri = item.icon
    else
        m.poster.uri = "pkg:/images/placeholder_poster.png"
    end if
    m.backdrop.uri = ""

    if item.mediaType = "series"
        m.playText.text = "VER EPISODIO 1"
        m.seriesSection.visible = false
    else
        m.playText.text = "REPRODUCIR"
        m.seriesSection.visible = false
    end if

    refreshFavoriteButton()
    focusView()
end sub

sub onLoadingChange()
    m.loadingLabel.visible = m.top.isLoading
end sub

sub onDetailDataChange()
    d = m.top.detailData
    if d = invalid then return
    m.detail = d

    m.titleLabel.text = DW_ToSafeString(d.title, m.titleLabel.text)
    m.plotLabel.text = DW_ToSafeString(d.plot, "Sin sinopsis disponible.")

    if DW_ToSafeString(d.cast, "") <> ""
        m.castLabel.text = "Elenco: " + d.cast
    else
        m.castLabel.text = ""
    end if

    if DW_ToSafeString(d.rating, "") <> ""
        m.metaRating.text = "★ " + DW_ToSafeString(d.rating)
    end if
    if DW_ToSafeString(d.genre, "") <> ""
        m.metaGenre.text = "Genero: " + d.genre
    end if
    if DW_ToSafeString(d.releaseDate, "") <> ""
        m.metaDate.text = "Estreno: " + d.releaseDate
    end if
    if DW_ToSafeString(d.duration, "") <> ""
        m.metaDuration.text = "Duracion: " + d.duration
    end if
    if DW_ToSafeString(d.director, "") <> ""
        m.metaDirector.text = "Director: " + d.director
    end if

    if DW_ToSafeString(d.poster, "") <> ""
        m.poster.uri = d.poster
    end if
    if DW_ToSafeString(d.backdrop, "") <> ""
        m.backdrop.uri = d.backdrop
    end if

    if m.baseItem <> invalid and m.baseItem.mediaType = "series"
        if type(d.seasons) = "roArray" and d.seasons.Count() > 0
            m.seasonsRaw = d.seasons
            m.seriesSection.visible = true
            populateSeasons()
            populateEpisodes(0)
        else
            m.seasonsRaw = []
            m.seriesSection.visible = false
        end if
    else
        m.seriesSection.visible = false
    end if
end sub

sub populateSeasons()
    root = CreateObject("roSGNode", "ContentNode")
    for i = 0 to m.seasonsRaw.Count() - 1
        s = m.seasonsRaw[i]
        node = root.CreateChild("ContentNode")
        node.title = DW_ToSafeString(s.name, "Temporada")
        node.AddFields({ isSelected: (i = m.activeSeasonIdx) })
    end for
    m.seasonList.content = root
end sub

sub populateEpisodes(seasonIdx as Integer)
    if seasonIdx < 0 or seasonIdx >= m.seasonsRaw.Count() then return
    m.activeSeasonIdx = seasonIdx
    s = m.seasonsRaw[seasonIdx]
    eps = s.episodes

    if m.seasonList.content <> invalid
        for i = 0 to m.seasonList.content.GetChildCount() - 1
            child = m.seasonList.content.GetChild(i)
            if child <> invalid and child.hasField("isSelected")
                child.isSelected = (i = seasonIdx)
            end if
        end for
    end if

    m.episodesHeader.text = UCase(DW_ToSafeString(s.name, "TEMPORADA")) + "  (" + eps.Count().ToStr().Trim() + " EPISODIOS)"

    root = CreateObject("roSGNode", "ContentNode")
    for each ep in eps
        node = root.CreateChild("ContentNode")
        node.title = DW_ToSafeString(ep.title, "Episodio")
        node.AddFields({
            episodeNum: DW_ToSafeString(ep.episodeNum, "")
            duration: DW_ToSafeString(ep.duration, "")
            plot: DW_ToSafeString(ep.plot, "")
        })
    end for
    m.episodeList.content = root
end sub

sub onSeasonFocused()
    idx = m.seasonList.itemFocused
    if idx >= 0 and idx < m.seasonsRaw.Count() and idx <> m.activeSeasonIdx
        populateEpisodes(idx)
    end if
end sub

sub onSeasonSelected()
    idx = m.seasonList.itemSelected
    if idx >= 0 and idx < m.seasonsRaw.Count()
        populateEpisodes(idx)
        m.zone = "episodes"
        updateButtonFocus()
        m.episodeList.setFocus(true)
    end if
end sub

sub onEpisodeSelected()
    if m.activeSeasonIdx < 0 or m.activeSeasonIdx >= m.seasonsRaw.Count() then return
    eps = m.seasonsRaw[m.activeSeasonIdx].episodes
    epIdx = m.episodeList.itemSelected
    if epIdx < 0 or epIdx >= eps.Count() then return

    ep = eps[epIdx]
    m.top.playMedia = {
        mediaType: "episode"
        id: ep.id
        title: m.titleLabel.text + " - T" + ep.seasonNum + "E" + ep.episodeNum + " " + ep.title
        ext: DW_ToSafeString(ep.ext, "mp4")
        icon: DW_ToSafeString(ep.icon, m.poster.uri)
        parentItem: m.baseItem
    }
end sub

sub refreshFavoriteButton()
    if m.baseItem = invalid then return
    isFav = DW_IsFavorite(m.baseItem.mediaType, m.baseItem.id)
    if isFav
        m.favText.text = "★ EN FAVORITOS"
        m.favText.color = "#FFC629FF"
    else
        m.favText.text = "☆ AGREGAR FAVORITO"
        m.favText.color = "#E5F1FAFF"
    end if
end sub

sub updateButtonFocus()
    inButtons = (m.zone = "buttons")

    if inButtons and m.btnIndex = 0
        m.playBorder.color = "#4FD1FFFF"
        m.playBg.color = "#12A0E7FF"
    else
        m.playBorder.color = "#12A0E788"
        m.playBg.color = "#0C5A85FF"
    end if

    if inButtons and m.btnIndex = 1
        m.favBorder.color = "#4FD1FFFF"
        m.favBg.color = "#12A0E7DD"
    else
        m.favBorder.color = "#264763FF"
        m.favBg.color = "#112436FF"
    end if

    if inButtons and m.btnIndex = 2
        m.backBorder.color = "#4FD1FFFF"
        m.backBg.color = "#12A0E7DD"
    else
        m.backBorder.color = "#264763FF"
        m.backBg.color = "#112436FF"
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if key = "back"
        if m.zone = "episodes"
            m.zone = "seasons"
            m.seasonList.setFocus(true)
            return true
        else if m.zone = "seasons"
            m.zone = "buttons"
            m.top.setFocus(true)
            updateButtonFocus()
            return true
        else
            m.top.closeDetail = true
            return true
        end if
    end if

    if m.zone = "buttons"
        if key = "left"
            if m.btnIndex > 0
                m.btnIndex = m.btnIndex - 1
                updateButtonFocus()
                return true
            end if
        else if key = "right"
            if m.btnIndex < 2
                m.btnIndex = m.btnIndex + 1
                updateButtonFocus()
                return true
            end if
        else if key = "down"
            if m.seasonsRaw.Count() > 0
                m.zone = "seasons"
                updateButtonFocus()
                m.seasonList.setFocus(true)
                return true
            end if
        else if key = "OK"
            if m.btnIndex = 0
                handlePrimaryPlay()
            else if m.btnIndex = 1
                if m.baseItem <> invalid
                    m.top.toggleFavorite = m.baseItem
                end if
            else if m.btnIndex = 2
                m.top.closeDetail = true
            end if
            return true
        end if
    else if m.zone = "seasons"
        if key = "up" and m.seasonList.itemFocused = 0
            m.zone = "buttons"
            m.top.setFocus(true)
            updateButtonFocus()
            return true
        else if key = "right"
            m.zone = "episodes"
            m.episodeList.setFocus(true)
            return true
        end if
    else if m.zone = "episodes"
        if key = "left"
            m.zone = "seasons"
            m.seasonList.setFocus(true)
            return true
        else if key = "up" and m.episodeList.itemFocused = 0
            m.zone = "buttons"
            m.top.setFocus(true)
            updateButtonFocus()
            return true
        end if
    end if

    return false
end function

sub handlePrimaryPlay()
    if m.baseItem = invalid then return

    if m.baseItem.mediaType = "series"
        if m.seasonsRaw.Count() > 0 and m.seasonsRaw[0].episodes.Count() > 0
            ep = m.seasonsRaw[0].episodes[0]
            m.top.playMedia = {
                mediaType: "episode"
                id: ep.id
                title: m.titleLabel.text + " - T" + ep.seasonNum + "E" + ep.episodeNum + " " + ep.title
                ext: DW_ToSafeString(ep.ext, "mp4")
                icon: DW_ToSafeString(ep.icon, m.poster.uri)
                parentItem: m.baseItem
            }
        end if
    else
        ext = DW_ToSafeString(m.baseItem.ext, "mp4")
        if m.detail <> invalid and DW_ToSafeString(m.detail.ext, "") <> ""
            ext = m.detail.ext
        end if
        m.top.playMedia = {
            mediaType: "vod"
            id: m.baseItem.id
            title: m.titleLabel.text
            ext: ext
            icon: DW_ToSafeString(m.baseItem.icon, "")
            parentItem: m.baseItem
        }
    end if
end sub
