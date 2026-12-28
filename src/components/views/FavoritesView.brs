sub init()
    m.zone = "tabs" ' "tabs" or "grid"
    m.tabIndex = 0
    m.filterModes = ["all", "live", "vod", "series"]
    m.allFavs = []
    m.filteredFavs = []

    m.tabBgs = [
        m.top.findNode("tabBg0"),
        m.top.findNode("tabBg1"),
        m.top.findNode("tabBg2"),
        m.top.findNode("tabBg3")
    ]
    m.tabLbls = [
        m.top.findNode("tabLbl0"),
        m.top.findNode("tabLbl1"),
        m.top.findNode("tabLbl2"),
        m.top.findNode("tabLbl3")
    ]
    m.favGrid = m.top.findNode("favGrid")
    m.emptyLabel = m.top.findNode("emptyLabel")
    m.countLabel = m.top.findNode("countLabel")

    m.favGrid.ObserveField("itemSelected", "onFavSelected")
    m.top.ObserveField("focusedChild", "onViewFocusChanged")
    updateTabVisual()
end sub

sub onViewFocusChanged()
    updateTabVisual()
end sub

sub focusView()
    if m.filteredFavs.Count() > 0 and m.zone = "grid"
        m.favGrid.setFocus(true)
    else
        m.zone = "tabs"
        m.top.setFocus(true)
    end if
    updateTabVisual()
end sub

sub onFavoritesChange()
    arr = m.top.favoritesData
    if arr = invalid or type(arr) <> "roArray" then arr = []
    m.allFavs = arr
    applyFilter()
end sub

sub applyFilter()
    mode = m.filterModes[m.tabIndex]
    m.filteredFavs = []
    for each entry in m.allFavs
        if entry <> invalid
            if mode = "all" or entry.mediaType = mode
                m.filteredFavs.Push(entry)
            end if
        end if
    end for

    root = CreateObject("roSGNode", "ContentNode")
    for each item in m.filteredFavs
        node = root.CreateChild("ContentNode")
        node.title = DW_ToSafeString(item.title, "Sin titulo")
        node.HDPosterUrl = DW_ToSafeString(item.icon, "")
        node.AddFields({ mediaType: DW_ToSafeString(item.mediaType, "live") })
    end for

    m.favGrid.content = root
    m.emptyLabel.visible = (m.filteredFavs.Count() = 0)
    m.favGrid.visible = (m.filteredFavs.Count() > 0)
    m.countLabel.text = m.filteredFavs.Count().ToStr().Trim() + " elemento(s)   |   *: Quitar de favoritos"

    if m.filteredFavs.Count() = 0 and m.zone = "grid"
        m.zone = "tabs"
        m.top.setFocus(true)
    end if
    updateTabVisual()
end sub

sub onFavSelected()
    idx = m.favGrid.itemSelected
    if idx >= 0 and idx < m.filteredFavs.Count()
        m.top.selectItem = m.filteredFavs[idx]
    end if
end sub

sub updateTabVisual()
    for i = 0 to 3
        if m.zone = "tabs" and m.top.hasFocus() and i = m.tabIndex
            m.tabBgs[i].color = "#12A0E7FF"
            m.tabLbls[i].color = "#FFFFFFFF"
        else if i = m.tabIndex
            m.tabBgs[i].color = "#173D59FF"
            m.tabLbls[i].color = "#4FD1FFFF"
        else
            m.tabBgs[i].color = "#102130CC"
            m.tabLbls[i].color = "#A9C0D4FF"
        end if
    end for
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if m.zone = "tabs"
        if key = "left"
            if m.tabIndex > 0
                m.tabIndex = m.tabIndex - 1
                applyFilter()
            else
                m.top.exitLeft = true
            end if
            return true
        else if key = "right"
            if m.tabIndex < 3
                m.tabIndex = m.tabIndex + 1
                applyFilter()
            end if
            return true
        else if key = "down" or key = "OK"
            if m.filteredFavs.Count() > 0
                m.zone = "grid"
                updateTabVisual()
                m.favGrid.setFocus(true)
                return true
            end if
        else if key = "back"
            m.top.exitLeft = true
            return true
        end if
    else if m.zone = "grid"
        if key = "up" and m.favGrid.itemFocused < 4
            m.zone = "tabs"
            m.top.setFocus(true)
            updateTabVisual()
            return true
        else if key = "left" and (m.favGrid.itemFocused mod 4) = 0
            m.top.exitLeft = true
            return true
        else if key = "back"
            m.zone = "tabs"
            m.top.setFocus(true)
            updateTabVisual()
            return true
        else if key = "options"
            idx = m.favGrid.itemFocused
            if idx >= 0 and idx < m.filteredFavs.Count()
                m.top.toggleFavorite = m.filteredFavs[idx]
                return true
            end if
        end if
    end if

    return false
end function
