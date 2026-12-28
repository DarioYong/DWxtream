' DWxtream formatting, URL, Base64 EPG, and safe type helpers

function DW_ToSafeString(val as Dynamic, defaultVal = "" as String) as String
    if val = invalid then return defaultVal
    valType = type(val)
    if valType = "String" or valType = "roString"
        return val
    else if valType = "Integer" or valType = "roInt" or valType = "roInteger" or valType = "LongInteger" or valType = "roLongInteger"
        return val.ToStr().Trim()
    else if valType = "Float" or valType = "roFloat" or valType = "Double" or valType = "roDouble"
        return val.ToStr().Trim()
    else if valType = "Boolean" or valType = "roBoolean"
        if val then return "true"
        return "false"
    end if
    return defaultVal
end function

function DW_NormalizeServerUrl(rawUrl as String) as String
    cleaned = rawUrl.Trim()
    if cleaned = "" then return ""

    lower = LCase(cleaned)
    if Left(lower, 7) <> "http://" and Left(lower, 8) <> "https://"
        cleaned = "http://" + cleaned
    end if

    ' Strip any trailing slashes
    while Right(cleaned, 1) = "/"
        cleaned = Left(cleaned, Len(cleaned) - 1)
    end while

    ' Strip accidental /player_api.php suffix if user pasted the full API URL
    lower = LCase(cleaned)
    apiIdx = Instr(1, lower, "/player_api.php")
    if apiIdx > 0
        cleaned = Left(cleaned, apiIdx - 1)
    end if

    return cleaned
end function

function DW_UrlEscape(value as String) as String
    xfer = CreateObject("roUrlTransfer")
    if xfer <> invalid
        return xfer.Escape(value)
    end if
    return value
end function

function DW_BuildApiUrl(serverUrl as String, username as String, password as String, extraQuery = "" as String) as String
    base = DW_NormalizeServerUrl(serverUrl)
    u = DW_UrlEscape(username.Trim())
    p = DW_UrlEscape(password.Trim())
    url = base + "/player_api.php?username=" + u + "&password=" + p
    if extraQuery <> ""
        url = url + "&" + extraQuery
    end if
    return url
end function

function DW_BuildLiveStreamUrl(creds as Object, streamId as String, formatOverride = "" as String) as String
    base = DW_NormalizeServerUrl(DW_ToSafeString(creds.serverUrl))
    u = DW_UrlEscape(DW_ToSafeString(creds.username).Trim())
    p = DW_UrlEscape(DW_ToSafeString(creds.password).Trim())
    ext = formatOverride
    if ext = ""
        ext = DW_ToSafeString(creds.liveFormat, "m3u8")
    end if
    if ext <> "ts" and ext <> "m3u8"
        ext = "m3u8"
    end if
    return base + "/live/" + u + "/" + p + "/" + streamId + "." + ext
end function

function DW_BuildVodStreamUrl(creds as Object, streamId as String, containerExt = "mp4" as String) as String
    base = DW_NormalizeServerUrl(DW_ToSafeString(creds.serverUrl))
    u = DW_UrlEscape(DW_ToSafeString(creds.username).Trim())
    p = DW_UrlEscape(DW_ToSafeString(creds.password).Trim())
    ext = containerExt.Trim()
    if ext = "" then ext = "mp4"
    return base + "/movie/" + u + "/" + p + "/" + streamId + "." + ext
end function

function DW_BuildSeriesEpisodeUrl(creds as Object, episodeId as String, containerExt = "mp4" as String) as String
    base = DW_NormalizeServerUrl(DW_ToSafeString(creds.serverUrl))
    u = DW_UrlEscape(DW_ToSafeString(creds.username).Trim())
    p = DW_UrlEscape(DW_ToSafeString(creds.password).Trim())
    ext = containerExt.Trim()
    if ext = "" then ext = "mp4"
    return base + "/series/" + u + "/" + p + "/" + episodeId + "." + ext
end function

function DW_GetStreamFormat(ext as String, isLive = false as Boolean) as String
    lower = LCase(ext.Trim())
    if lower = "m3u8" or lower = "hls"
        return "hls"
    else if lower = "mp4" or lower = "m4v" or lower = "mov"
        return "mp4"
    else if lower = "mkv"
        return "mkv"
    else if lower = "mpd" or lower = "dash"
        return "dash"
    else if lower = "ts"
        return "ts"
    else if lower = "ism"
        return "ism"
    end if
    if isLive then return "hls"
    return "mp4"
end function

function DW_DecodeBase64(b64 as String) as String
    if b64 = "" then return ""
    ba = CreateObject("roByteArray")
    if ba = invalid then return b64
    ba.FromBase64String(b64)
    decoded = ba.ToAsciiString()
    if decoded = "" or decoded = invalid
        return b64
    end if
    return decoded
end function

function DW_PadTwo(n as Integer) as String
    if n < 10
        return "0" + n.ToStr().Trim()
    end if
    return n.ToStr().Trim()
end function

function DW_FormatClockNow() as String
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    return DW_PadTwo(dt.GetHours()) + ":" + DW_PadTwo(dt.GetMinutes())
end function

function DW_FormatEpochDate(tsVal as Dynamic) as String
    tsStr = DW_ToSafeString(tsVal)
    if tsStr = "" or tsStr = "0" or LCase(tsStr) = "null"
        return "Sin vencimiento"
    end if
    tsInt = Int(Val(tsStr))
    if tsInt <= 0 then return "Sin vencimiento"
    dt = CreateObject("roDateTime")
    dt.FromSeconds(tsInt)
    dt.ToLocalTime()
    return DW_PadTwo(dt.GetDayOfMonth()) + "/" + DW_PadTwo(dt.GetMonth()) + "/" + dt.GetYear().ToStr().Trim()
end function

function DW_FormatEpochTime(tsVal as Dynamic) as String
    tsStr = DW_ToSafeString(tsVal)
    if tsStr = "" then return ""
    tsInt = Int(Val(tsStr))
    if tsInt <= 0 then return ""
    dt = CreateObject("roDateTime")
    dt.FromSeconds(tsInt)
    dt.ToLocalTime()
    return DW_PadTwo(dt.GetHours()) + ":" + DW_PadTwo(dt.GetMinutes())
end function

function DW_FormatDuration(seconds as Integer) as String
    if seconds < 0 then seconds = 0
    hrs = Int(seconds / 3600)
    mins = Int((seconds mod 3600) / 60)
    secs = seconds mod 60
    if hrs > 0
        return hrs.ToStr().Trim() + ":" + DW_PadTwo(mins) + ":" + DW_PadTwo(secs)
    end if
    return DW_PadTwo(mins) + ":" + DW_PadTwo(secs)
end function

function DW_MaskPassword(pwd as String) as String
    if pwd = "" then return ""
    stars = ""
    for i = 1 to Len(pwd)
        stars = stars + "*"
    end for
    return stars
end function
