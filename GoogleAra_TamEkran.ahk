#Requires AutoHotkey v2.0

; 1. Yapay zekâ - Claude
^+y::
{
    A_Clipboard := ""
    Send "^c"

    if ClipWait(2)
    {
        aranan := A_Clipboard
        Run "claude://claude.ai/new?q=" . UrlEncode(aranan)
    }
}

; 2. Google'da ara; seçili metin yoksa Google'ı açıp sesli yazmayı başlat
^+g::
{
    A_Clipboard := ""
    Send "^c"

    if ClipWait(0.4)
    {
        aranan := A_Clipboard
        Run "https://www.google.com/search?q=" . UrlEncode(aranan)
    }
    else
    {
        Run "https://www.google.com"
        Sleep 1800
        Send "#h"
    }
}

; 3. Türkçeye çevir
^+ç::
{
    A_Clipboard := ""
    Send "^c"

    if ClipWait(2)
    {
        aranan := A_Clipboard
        Run "https://translate.google.com/?sl=auto&tl=tr&text=" . UrlEncode(aranan) . "&op=translate"
    }
}

; Metni URL biçimine dönüştür
UrlEncode(str)
{
    buf := Buffer(StrPut(str, "UTF-8"))
    size := StrPut(str, buf, "UTF-8") - 1
    encoded := ""

    Loop size
    {
        b := NumGet(buf, A_Index - 1, "UChar")

        if ((b >= 48 && b <= 57)
        || (b >= 65 && b <= 90)
        || (b >= 97 && b <= 122)
        || b = 45 || b = 46 || b = 95 || b = 126)
            encoded .= Chr(b)
        else
            encoded .= Format("%{:02X}", b)
    }

    return encoded
}
#+t:: TemaDegistir()
^!t:: Run("ms-settings:colors")

TemaDegistir() {
    anahtar := "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"

    ; Şu anki durumu oku (1 = açık tema, 0 = koyu tema)
    mevcut := RegRead(anahtar, "AppsUseLightTheme", 1)
    yeni := mevcut ? 0 : 1

    ; Hem uygulamaları hem Windows'un kendisini (görev çubuğu, Başlat) değiştir
    RegWrite(yeni, "REG_DWORD", anahtar, "AppsUseLightTheme")
    RegWrite(yeni, "REG_DWORD", anahtar, "SystemUsesLightTheme")

    ; Açık pencerelere "tema değişti" haberini gönder ki hemen uygulansın
    DllCall("SendMessageTimeout"
        , "Ptr", 0xFFFF            ; tüm pencereler
        , "UInt", 0x1A             ; ayar değişti mesajı
        , "Ptr", 0
        , "Str", "ImmersiveColorSet"
        , "UInt", 2                ; yanıt vermeyen pencereyi bekleme
        , "UInt", 5000
        , "Ptr", 0)

    ; Ekranda kısa bir bilgi göster
    ToolTip(yeni ? "☀ Açık tema" : "🌙 Koyu tema")
    SetTimer(() => ToolTip(), -1200)
}

; Sağ fare tuşuna çift tıklayınca F11 (tam ekran)
~RButton::
{
    if (A_PriorHotkey = "~RButton" && A_TimeSincePriorHotkey < 350)
        Send "{F11}"
}
