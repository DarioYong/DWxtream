sub init()
    m.bg = m.top.findNode("bg")
    m.accentBar = m.top.findNode("accentBar")
    m.badgeBg = m.top.findNode("badgeBg")
    m.epNum = m.top.findNode("epNum")
    m.title = m.top.findNode("title")
    m.meta = m.top.findNode("meta")
    m.playIcon = m.top.findNode("playIcon")
end sub

sub onContentChange()
    content = m.top.itemContent
    if content = invalid then return

    m.title.text = content.title
    ep = ""
    if content.hasField("episodeNum") then ep = content.episodeNum
    m.epNum.text = "E" + ep

    dur = ""
    if content.hasField("duration") and content.duration <> ""
        dur = "Duracion: " + content.duration
    end if
    if content.hasField("plot") and content.plot <> ""
        if dur <> "" then dur = dur + "  |  " + content.plot else dur = content.plot
    end if
    m.meta.text = dur
    onFocusChange()
end sub

sub onFocusChange()
    if m.top.itemHasFocus
        m.bg.color = "#12A0E7EE"
        m.accentBar.visible = true
        m.badgeBg.color = "#082940FF"
        m.epNum.color = "#FFFFFFFF"
        m.title.color = "#FFFFFFFF"
        m.meta.color = "#E6F4FFFF"
        m.playIcon.visible = true
        m.playIcon.blendColor = "#FFFFFFFF"
    else
        m.bg.color = "#112130CC"
        m.accentBar.visible = false
        m.badgeBg.color = "#173852FF"
        m.epNum.color = "#4FD1FFFF"
        m.title.color = "#E8F1F8FF"
        m.meta.color = "#8AA6BDFF"
        m.playIcon.visible = false
    end if
end sub
