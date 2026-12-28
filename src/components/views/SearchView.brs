sub init()
    m.zone = "input" ' "input" or "results"
    m.lastQuery = ""
    m.resultsRaw = []

    m.searchBorder = m.top.findNode("searchBorder")
    m.searchBg = m.top.findNode("searchBg")
    m.queryLabel = m.top.findNode("queryLabel")
    m.statusLabel = m.top.findNode("statusLabel")
    m.resultsGrid = m.top.findNode("resultsGrid")
    m.emptyLabel = m.top.findNode("emptyLabel")

    m.resultsGrid.ObserveField("itemSelected", "onResultSelected")
    m.top.ObserveField("focusedChild", "onViewFocusChanged")
    updateInputVisual()
end sub

sub onViewFocusChanged()
    updateInputVisual()
end sub

sub focusView()
    if m.zone = "results" and m.resultsRaw.Count() > 0
        m.resultsGrid.setFocus(true)
    else
        m.zone = "input"
        m.top.setFocus(true)
    end if
    updateInputVisual()
end sub

sub onKeyboardResult()
    res = m.top.keyboardResult
    if res = invalid then return
    if res.accepted = true
        q = DW_ToSafeString(res.text).Trim()
        m.lastQuery = q
        if q <> ""
            m.queryLabel.text = q
            m.queryLabel.color = "#FFFFFFFF"
            m.top.executeSearch = q
        else
            m.queryLabel.text = "Presiona OK para buscar canales, peliculas o series..."
            m.queryLabel.color = "#C5D8E8FF"
        end if
    end if
    m.zone = "input"
    m.top.setFocus(true)
    updateInputVisual()
end sub

sub onLoadingChange()
    if m.top.isLoading
        m.statusLabel.text = "Buscando '" + m.lastQuery + "' en tu servidor Xtream..."
        m.emptyLabel.visible = true
        m.emptyLabel.text = "Buscando en TV en Vivo, Peliculas y Series..."
        m.resultsGrid.visible = false
    end if
end sub

sub onResultsChange()
    arr = m.top.searchResults
    if arr = invalid or type(arr) <> "roArray" then arr = []
    m.resultsRaw = arr

    root = CreateObject("roSGNode", "ContentNode")
    for each entry in arr
        if entry <> invalid
            node = root.CreateChild("ContentNode")
            node.title = DW_ToSafeString(entry.title, "Sin titulo")
            node.HDPosterUrl = DW_ToSafeString(entry.icon, "")
            node.AddFields({ mediaType: DW_ToSafeString(entry.mediaType, "live") })
        end if
    end for

    m.resultsGrid.content = root
    if arr.Count() > 0
        m.statusLabel.text = arr.Count().ToStr().Trim() + " resultado(s) para '" + m.lastQuery + "'   |   *: Favorito"
        m.emptyLabel.visible = false
        m.resultsGrid.visible = true
        m.zone = "results"
        updateInputVisual()
        m.resultsGrid.setFocus(true)
    else
        m.statusLabel.text = "0 resultados para '" + m.lastQuery + "'"
        m.emptyLabel.visible = true
        m.emptyLabel.text = "No se encontraron coincidencias para '" + m.lastQuery + "'."
        m.resultsGrid.visible = false
    end if
end sub

sub onResultSelected()
    idx = m.resultsGrid.itemSelected
    if idx >= 0 and idx < m.resultsRaw.Count()
        m.top.selectItem = m.resultsRaw[idx]
    end if
end sub

sub updateInputVisual()
    if m.zone = "input" and m.top.hasFocus()
        m.searchBorder.color = "#4FD1FFFF"
        m.searchBg.color = "#173A54FF"
    else
        m.searchBorder.color = "#1E3B54FF"
        m.searchBg.color = "#102130E0"
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if m.zone = "input"
        if key = "OK"
            m.top.openKeyboard = {
                fieldName: "search"
                title: "Buscar en DWxtream"
                hint: "Escribe canal, pelicula o serie..."
                text: m.lastQuery
                secure: false
            }
            return true
        else if key = "down"
            if m.resultsRaw.Count() > 0
                m.zone = "results"
                updateInputVisual()
                m.resultsGrid.setFocus(true)
                return true
            end if
        else if key = "left" or key = "back"
            m.top.exitLeft = true
            return true
        end if
    else if m.zone = "results"
        if key = "up" and m.resultsGrid.itemFocused < 4
            m.zone = "input"
            m.top.setFocus(true)
            updateInputVisual()
            return true
        else if key = "left" and (m.resultsGrid.itemFocused mod 4) = 0
            m.top.exitLeft = true
            return true
        else if key = "back"
            m.zone = "input"
            m.top.setFocus(true)
            updateInputVisual()
            return true
        else if key = "options"
            idx = m.resultsGrid.itemFocused
            if idx >= 0 and idx < m.resultsRaw.Count()
                m.top.toggleFavorite = m.resultsRaw[idx]
                return true
            end if
        end if
    end if

    return false
end function
