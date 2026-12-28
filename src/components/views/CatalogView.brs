sub init()
    m.categoriesRaw = []
    m.itemsRaw = []
    m.activeCatIdx = 0
    m.zone = "categories" ' "categories" or "grid"

    m.categoryList = m.top.findNode("categoryList")
    m.posterGrid = m.top.findNode("posterGrid")
    m.headerTitle = m.top.findNode("headerTitle")
    m.focusedTitle = m.top.findNode("focusedTitle")
    m.emptyLabel = m.top.findNode("emptyLabel")

    m.categoryList.ObserveField("itemSelected", "onCategorySelected")
    m.posterGrid.ObserveField("itemFocused", "onPosterFocused")
    m.posterGrid.ObserveField("itemSelected", "onPosterSelected")
end sub

sub focusView()
    if m.zone = "grid" and m.itemsRaw.Count() > 0
        m.posterGrid.setFocus(true)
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
    if m.categoryList.content <> invalid
        for i = 0 to m.categoryList.content.GetChildCount() - 1
            child = m.categoryList.content.GetChild(i)
            if child <> invalid and child.hasField("isSelected")
                child.isSelected = (i = idx)
            end if
        end for
    end if

    cat = m.categoriesRaw[idx]
    m.headerTitle.text = UCase(DW_ToSafeString(cat.name, "CATALOGO"))
    m.top.categorySelected = DW_ToSafeString(cat.id, "ALL")
end sub

sub onItemsChange()
    arr = m.top.items
    if arr = invalid or type(arr) <> "roArray" then arr = []
    m.itemsRaw = arr

    buildPosterNodes()

    if arr.Count() > 0
        m.emptyLabel.visible = false
        m.posterGrid.visible = true
        labelPrefix = "PELICULAS"
        if m.top.mediaMode = "series" then labelPrefix = "SERIES"
        m.headerTitle.text = labelPrefix + " (" + arr.Count().ToStr().Trim() + ")"
        m.focusedTitle.text = DW_ToSafeString(arr[0].title, "")
        if m.top.isInFocusChain()
            m.zone = "grid"
            m.posterGrid.setFocus(true)
        end if
    else
        m.emptyLabel.visible = true
        m.posterGrid.visible = false
        m.focusedTitle.text = ""
    end if
end sub

sub buildPosterNodes()
    favs = DW_LoadFavorites()
    favMap = {}
    mode = m.top.mediaMode
    for each f in favs
        if f <> invalid and f.mediaType = mode
            favMap[f.id] = true
        end if
    end for

    root = CreateObject("roSGNode", "ContentNode")
    for each entry in m.itemsRaw
        node = root.CreateChild("ContentNode")
        node.title = DW_ToSafeString(entry.title, "Sin titulo")
        node.HDPosterUrl = DW_ToSafeString(entry.icon, "")
        node.AddFields({
            rating: DW_ToSafeString(entry.rating, "")
            isFavorite: favMap.DoesExist(entry.id)
        })
    end for
    m.posterGrid.content = root
end sub

sub refreshFavorites()
    if m.posterGrid.content = invalid then return
    favs = DW_LoadFavorites()
    favMap = {}
    mode = m.top.mediaMode
    for each f in favs
        if f <> invalid and f.mediaType = mode
            favMap[f.id] = true
        end if
    end for

    for i = 0 to m.itemsRaw.Count() - 1
        child = m.posterGrid.content.GetChild(i)
        if child <> invalid and child.hasField("isFavorite")
            child.isFavorite = favMap.DoesExist(m.itemsRaw[i].id)
        end if
    end for
end sub

sub onLoadingChange()
    if m.top.isLoading
        m.emptyLabel.visible = true
        m.emptyLabel.text = "Cargando catalogo..."
    else
        m.emptyLabel.text = "No hay titulos en esta categoria."
        m.emptyLabel.visible = (m.itemsRaw.Count() = 0)
    end if
end sub

sub onPosterFocused()
    idx = m.posterGrid.itemFocused
    if idx >= 0 and idx < m.itemsRaw.Count()
        m.focusedTitle.text = DW_ToSafeString(m.itemsRaw[idx].title, "")
    end if
end sub

sub onPosterSelected()
    idx = m.posterGrid.itemSelected
    if idx >= 0 and idx < m.itemsRaw.Count()
        m.top.itemChosen = m.itemsRaw[idx]
    end if
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false

    if key = "left"
        if m.zone = "grid"
            if (m.posterGrid.itemFocused mod 5) = 0
                m.zone = "categories"
                m.categoryList.setFocus(true)
                return true
            end if
        else
            m.top.exitLeft = true
            return true
        end if
    else if key = "right"
        if m.zone = "categories" and m.itemsRaw.Count() > 0
            m.zone = "grid"
            m.posterGrid.setFocus(true)
            return true
        end if
    else if key = "back"
        if m.zone = "grid"
            m.zone = "categories"
            m.categoryList.setFocus(true)
            return true
        else
            m.top.exitLeft = true
            return true
        end if
    else if key = "options"
        if m.zone = "grid"
            idx = m.posterGrid.itemFocused
            if idx >= 0 and idx < m.itemsRaw.Count()
                m.top.toggleFavorite = m.itemsRaw[idx]
                return true
            end if
        end if
    end if

    return false
end function
