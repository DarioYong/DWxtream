sub init()
    m.focusIndex = 0
    m.serverUrl = ""
    m.username = ""
    m.password = ""
    m.liveFormat = "m3u8"
    m.editingField = ""

    m.borders = [
        m.top.findNode("border0"),
        m.top.findNode("border1"),
        m.top.findNode("border2"),
        m.top.findNode("border3"),
        m.top.findNode("border4"),
        m.top.findNode("border5")
    ]
    m.bgs = [
        m.top.findNode("bg0"),
        m.top.findNode("bg1"),
        m.top.findNode("bg2"),
        m.top.findNode("bg3"),
        m.top.findNode("bg4"),
        m.top.findNode("bg5")
    ]
    m.val0 = m.top.findNode("val0")
    m.val1 = m.top.findNode("val1")
    m.val2 = m.top.findNode("val2")
    m.val3 = m.top.findNode("val3")
    m.label4 = m.top.findNode("label4")
    m.btnCancel = m.top.findNode("btnCancel")
    m.statusLabel = m.top.findNode("statusLabel")

    refreshFields()
    updateFocusVisual()
end sub

sub focusView()
    m.top.setFocus(true)
    updateFocusVisual()
end sub

sub onInitialCredentials()
    creds = m.top.initialCredentials
    if creds = invalid then return
    m.serverUrl = DW_ToSafeString(creds.serverUrl, "")
    m.username = DW_ToSafeString(creds.username, "")
    m.password = DW_ToSafeString(creds.password, "")
    m.liveFormat = DW_ToSafeString(creds.liveFormat, "m3u8")
    refreshFields()
end sub

sub onAllowCancelChange()
    m.btnCancel.visible = m.top.allowCancel
    if not m.top.allowCancel and m.focusIndex = 5
        m.focusIndex = 4
    end if
    updateFocusVisual()
end sub

sub onLoadingChange()
    if m.top.isLoading
        m.label4.text = "CONECTANDO..."
        m.statusLabel.color = "#4FD1FFFF"
        m.statusLabel.text = "Autenticando con tu servidor Xtream Codes..."
    else
        m.label4.text = "CONECTAR AL SERVIDOR"
        if m.top.errorMessage = ""
            m.statusLabel.text = ""
        end if
    end if
end sub

sub onErrorChange()
    if m.top.errorMessage <> ""
        m.statusLabel.color = "#FF7070FF"
        m.statusLabel.text = m.top.errorMessage
    else if not m.top.isLoading
        m.statusLabel.text = ""
    end if
end sub

sub onKeyboardResult()
    res = m.top.keyboardResult
    if res = invalid then return
    if res.accepted = true
        fieldName = DW_ToSafeString(res.fieldName)
        val = DW_ToSafeString(res.text).Trim()
        if fieldName = "serverUrl"
            m.serverUrl = val
        else if fieldName = "username"
            m.username = val
        else if fieldName = "password"
            m.password = val
        end if
        refreshFields()
    end if
    m.top.setFocus(true)
    updateFocusVisual()
end sub

sub refreshFields()
    if m.serverUrl <> ""
        m.val0.text = m.serverUrl
        m.val0.color = "#FFFFFFFF"
    else
        m.val0.text = "Presiona OK para escribir la URL (ej. http://192.168.1.50:8080)"
        m.val0.color = "#6E8EA6FF"
    end if

    if m.username <> ""
        m.val1.text = m.username
        m.val1.color = "#FFFFFFFF"
    else
        m.val1.text = "Presiona OK para escribir tu usuario..."
        m.val1.color = "#6E8EA6FF"
    end if

    if m.password <> ""
        m.val2.text = DW_MaskPassword(m.password)
        m.val2.color = "#FFFFFFFF"
    else
        m.val2.text = "Presiona OK para escribir tu contrasena..."
        m.val2.color = "#6E8EA6FF"
    end if

    if m.liveFormat = "ts"
        m.val3.text = "MPEG-TS (.ts)  -  Alternativo (si tu servidor no entrega HLS)"
    else
        m.val3.text = "HLS (.m3u8)  -  Recomendado para Roku"
    end if
end sub

sub updateFocusVisual()
    for i = 0 to 5
        if i = m.focusIndex
            m.borders[i].color = "#4FD1FFFF"
            if i = 4
                m.bgs[i].color = "#12A0E7FF"
            else if i = 5
                m.bgs[i].color = "#2C4F6CFF"
            else
                m.bgs[i].color = "#183852FF"
            end if
        else
            if i = 4
                m.borders[i].color = "#12A0E7AA"
                m.bgs[i].color = "#0C5782FF"
            else if i = 5
                m.borders[i].color = "#2B4963FF"
                m.bgs[i].color = "#132535FF"
            else
                m.borders[i].color = "#21405BFF"
                m.bgs[i].color = "#0F202FFF"
            end if
        end if
    end for
end sub

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.top.isLoading then return true

    if key = "up"
        if m.focusIndex = 5
            m.focusIndex = 3
        else if m.focusIndex > 0
            m.focusIndex = m.focusIndex - 1
        end if
        updateFocusVisual()
        return true
    else if key = "down"
        if m.focusIndex < 4
            m.focusIndex = m.focusIndex + 1
        end if
        updateFocusVisual()
        return true
    else if key = "right"
        if m.focusIndex = 3
            toggleLiveFormat()
            return true
        else if m.focusIndex = 4 and m.top.allowCancel
            m.focusIndex = 5
            updateFocusVisual()
            return true
        end if
    else if key = "left"
        if m.focusIndex = 3
            toggleLiveFormat()
            return true
        else if m.focusIndex = 5
            m.focusIndex = 4
            updateFocusVisual()
            return true
        end if
    else if key = "OK"
        handleOk()
        return true
    else if key = "back"
        if m.top.allowCancel
            m.top.cancelRequested = true
            return true
        end if
    end if

    return false
end function

sub toggleLiveFormat()
    if m.liveFormat = "m3u8"
        m.liveFormat = "ts"
    else
        m.liveFormat = "m3u8"
    end if
    refreshFields()
end sub

sub handleOk()
    if m.focusIndex = 0
        seed = m.serverUrl
        if seed = "" then seed = "http://"
        m.top.openKeyboard = {
            fieldName: "serverUrl"
            title: "URL del Servidor Xtream"
            hint: "Ej. http://192.168.1.50:8080"
            text: seed
            secure: false
        }
    else if m.focusIndex = 1
        m.top.openKeyboard = {
            fieldName: "username"
            title: "Usuario Xtream"
            hint: "Nombre de usuario"
            text: m.username
            secure: false
        }
    else if m.focusIndex = 2
        m.top.openKeyboard = {
            fieldName: "password"
            title: "Contrasena Xtream"
            hint: "Contrasena"
            text: m.password
            secure: true
        }
    else if m.focusIndex = 3
        toggleLiveFormat()
    else if m.focusIndex = 4
        cleanUrl = DW_NormalizeServerUrl(m.serverUrl)
        if cleanUrl = "" or m.username.Trim() = ""
            m.top.errorMessage = "Ingresa al menos la URL del servidor y el usuario."
            return
        end if
        m.serverUrl = cleanUrl
        refreshFields()
        m.top.errorMessage = ""
        m.top.submitCredentials = {
            serverUrl: m.serverUrl
            username: m.username.Trim()
            password: m.password.Trim()
            liveFormat: m.liveFormat
        }
    else if m.focusIndex = 5
        m.top.cancelRequested = true
    end if
end sub
