' DWxtream persistent storage via roRegistrySection

function DW_GetRegistry() as Object
    return CreateObject("roRegistrySection", "DWxtream_v1")
end function

sub DW_SaveCredentials(serverUrl as String, username as String, password as String, liveFormat = "m3u8" as String)
    reg = DW_GetRegistry()
    if reg = invalid then return
    payload = {
        serverUrl: serverUrl
        username: username
        password: password
        liveFormat: liveFormat
    }
    reg.Write("credentials", FormatJson(payload))
    reg.Flush()
end sub

function DW_LoadCredentials() as Object
    reg = DW_GetRegistry()
    if reg = invalid then return invalid
    if not reg.Exists("credentials") then return invalid
    raw = reg.Read("credentials")
    if raw = "" then return invalid
    parsed = ParseJson(raw)
    if type(parsed) <> "roAssociativeArray" then return invalid
    if parsed.serverUrl = invalid or parsed.serverUrl = "" then return invalid
    if parsed.liveFormat = invalid or parsed.liveFormat = ""
        parsed.liveFormat = "m3u8"
    end if
    return parsed
end function

sub DW_ClearCredentials()
    reg = DW_GetRegistry()
    if reg = invalid then return
    if reg.Exists("credentials")
        reg.Delete("credentials")
        reg.Flush()
    end if
end sub

function DW_LoadFavorites() as Object
    reg = DW_GetRegistry()
    if reg = invalid then return []
    if not reg.Exists("favorites") then return []
    raw = reg.Read("favorites")
    if raw = "" then return []
    parsed = ParseJson(raw)
    if type(parsed) = "roArray"
        return parsed
    end if
    return []
end function

sub DW_SaveFavorites(favs as Object)
    reg = DW_GetRegistry()
    if reg = invalid then return
    reg.Write("favorites", FormatJson(favs))
    reg.Flush()
end sub

function DW_IsFavorite(mediaType as String, itemId as String) as Boolean
    favs = DW_LoadFavorites()
    for each entry in favs
        if entry <> invalid and entry.mediaType = mediaType and entry.id = itemId
            return true
        end if
    end for
    return false
end function

function DW_ToggleFavorite(item as Object) as Boolean
    favs = DW_LoadFavorites()
    updated = []
    removed = false

    for each entry in favs
        if entry <> invalid and entry.mediaType = item.mediaType and entry.id = item.id
            removed = true
        else if entry <> invalid
            updated.Push(entry)
        end if
    end for

    if not removed
        compact = {
            id: item.id
            mediaType: item.mediaType
            title: item.title
            icon: item.icon
            ext: item.ext
            rating: item.rating
            categoryId: item.categoryId
        }
        updated.Unshift(compact)
        ' Cap at 120 favorites to keep registry fast
        while updated.Count() > 120
            updated.Pop()
        end while
    end if

    DW_SaveFavorites(updated)
    return not removed
end function

function DW_LoadRecents() as Object
    reg = DW_GetRegistry()
    if reg = invalid then return []
    if not reg.Exists("recents") then return []
    raw = reg.Read("recents")
    if raw = "" then return []
    parsed = ParseJson(raw)
    if type(parsed) = "roArray"
        return parsed
    end if
    return []
end function

sub DW_AddRecent(item as Object)
    recents = DW_LoadRecents()
    updated = []
    compact = {
        id: item.id
        mediaType: item.mediaType
        title: item.title
        icon: item.icon
        ext: item.ext
        rating: item.rating
        categoryId: item.categoryId
    }
    updated.Push(compact)

    for each entry in recents
        if entry <> invalid and not (entry.mediaType = item.mediaType and entry.id = item.id)
            updated.Push(entry)
        end if
        if updated.Count() >= 20 then exit for
    end for

    reg = DW_GetRegistry()
    if reg <> invalid
        reg.Write("recents", FormatJson(updated))
        reg.Flush()
    end if
end sub

sub DW_ClearRecents()
    reg = DW_GetRegistry()
    if reg = invalid then return
    if reg.Exists("recents")
        reg.Delete("recents")
        reg.Flush()
    end if
end sub
