--------------------------------------------------------------------------------
-- main.lua
-- Kamen Rider Decade Tarot
-- Solar2D / Corona SDK
--------------------------------------------------------------------------------

local widget = require("widget")

--------------------------------------------------------------------------------
-- SCREEN
--------------------------------------------------------------------------------

local screenW = display.contentWidth
local screenH = display.contentHeight

local cx = display.contentCenterX

display.setDefault("background", 0, 0, 0)

math.randomseed(os.time())

--------------------------------------------------------------------------------
-- VARIABLES
--------------------------------------------------------------------------------

local riderTitle
local myTxt
local imgCard
local brooch
local myBtn
local henshinSound

local card
local currentRequest = 0

--------------------------------------------------------------------------------
-- RIDER DATABASE
--------------------------------------------------------------------------------

local riders = {
    {name = "Faiz", text = "555.txt"},
    {name = "Unknown", text = "8848.txt"},
    {name = "Drive", text = "Drive.txt"},
    {name = "Fourze", text = "Foure.txt"},
    {name = "Ghost", text = "Ghost.txt"},
    {name = "OOO", text = "OOO.txt"},
    {name = "Wizard", text = "Wizard.txt"},
    {name = "Zi-O", text = "shiwang.txt"},
    {name = "W", text = "w.txt"},
    {name = "Agito", text = "Agito.txt"},
    {name = "Build", text = "Build.txt"},
    {name = "Blade", text = "Blade.txt"},
    {name = "Hibiki", text = "Hibiki.txt"},
    {name = "Decade", text = "Decade.txt"},
    {name = "Kiva", text = "Kiva.txt"},
    {name = "Kabuto", text = "Kabuto.txt"},
    {name = "Den-O", text = "Den-O.txt"},
    {name = "Kuuga", text = "Kuuga.txt"},
    {name = "Ex-Aid", text = "Ex-Aid.txt"},
    {name = "Gaim", text = "Gaim.txt"},
    {name = "Ryuki", text = "Ryuki.txt"}
}

--------------------------------------------------------------------------------
-- LAYOUT SETTINGS
--------------------------------------------------------------------------------

-- Rider image area
local imageY = screenH * 0.27
local maxImageWidth = screenW - 60
local maxImageHeight = screenH * 0.40

-- Rider title
local titleY = screenH * 0.54

-- Description
local descriptionY = screenH * 0.68
local descriptionHeight = screenH * 0.20

-- Belt (increased width and height for Decade.png)
local beltMaxWidth = screenW - 40
local beltMaxHeight = screenH * 0.26
local beltY = screenH - (beltMaxHeight / 2) - 8

--------------------------------------------------------------------------------
-- FIT IMAGE
--------------------------------------------------------------------------------

local function fitImage(img, maxWidth, maxHeight)

    if not img then
        return
    end

    if img.width <= 0 or img.height <= 0 then
        return
    end

    local scaleX = maxWidth / img.width
    local scaleY = maxHeight / img.height

    local scale = math.min(scaleX, scaleY)

    img.xScale = scale
    img.yScale = scale

end

--------------------------------------------------------------------------------
-- LOAD LOCAL TXT
--------------------------------------------------------------------------------

local function loadLocalText(filename)

    local path = system.pathForFile(
        "content/" .. filename,
        system.ResourceDirectory
    )

    if not path then
        return "Description file not found: " .. filename
    end

    local file = io.open(path, "r")

    if not file then
        return "Cannot open description: " .. filename
    end

    local content = file:read("*a")

    io.close(file)

    if not content or content == "" then
        return "No description available."
    end

    -- Remove first line if it already contains the Rider title
    local firstLine, remainingText =
        content:match("^([^\r\n]*)[\r\n]+(.*)$")

    if firstLine and firstLine:match("^%s*Kamen Rider") then
        content = remainingText
    end

    return content

end

--------------------------------------------------------------------------------
-- IMAGE DOWNLOAD LISTENER
--------------------------------------------------------------------------------

local function makeImageListener(requestID)

    return function(event)

        -- Ignore old downloads if another Rider was selected
        if requestID ~= currentRequest then
            return
        end

        if event.isError then
            myTxt.text = "Image download failed.\nPlease try again."
            return
        end

        if imgCard then
            display.remove(imgCard)
            imgCard = nil
        end

        if not event.response or not event.response.filename then
            myTxt.text = "Image file could not be loaded."
            return
        end

        imgCard = display.newImage(
            event.response.filename,
            event.response.baseDirectory,
            cx,
            imageY
        )

        if imgCard then

            fitImage(
                imgCard,
                maxImageWidth,
                maxImageHeight
            )

        else
            myTxt.text = "Unable to display Rider image."
        end

    end

end

--------------------------------------------------------------------------------
-- RANDOM RIDER
--------------------------------------------------------------------------------

local function randomCard()

    currentRequest = currentRequest + 1

    local requestID = currentRequest

    card = math.random(1, #riders)

    local rider = riders[card]

    -- Update title
    riderTitle.text = rider.name

    -- Load local description
    myTxt.text = loadLocalText(rider.text)

    -- GitHub image URL
    local imageNumber = string.format("%02d", card)

    local baseURL =
        "https://raw.githubusercontent.com/Zymm3r/Kamen/refs/heads/main/content/"

    local imageURL = baseURL .. imageNumber .. ".jpg"

    -- Temporary image filename
    local localName = "rider_" .. imageNumber .. ".jpg"

    -- Download image
    network.download(
        imageURL,
        "GET",
        makeImageListener(requestID),
        {},
        localName,
        system.TemporaryDirectory
    )

end

--------------------------------------------------------------------------------
-- RIDER TITLE
--------------------------------------------------------------------------------

riderTitle = display.newText({
    text = "Kamen Rider",
    x = cx,
    y = titleY,
    width = screenW - 40,
    height = 35,
    font = native.systemFontBold,
    fontSize = 22,
    align = "center"
})

riderTitle:setFillColor(1, 1, 1)

--------------------------------------------------------------------------------
-- RIDER DESCRIPTION
--------------------------------------------------------------------------------

myTxt = display.newText({
    text = "Touch the red button on the Decade belt to transform!",
    x = cx,
    y = descriptionY,
    width = screenW - 45,
    height = descriptionHeight,
    font = native.systemFont,
    fontSize = 15,
    align = "center"
})

myTxt:setFillColor(0.95, 0.95, 0.95)

--------------------------------------------------------------------------------
-- DECADE BELT
--------------------------------------------------------------------------------

brooch = display.newImage(
    "Decade.png",
    cx,
    beltY
)

if brooch then

    fitImage(
        brooch,
        beltMaxWidth,
        beltMaxHeight
    )

    brooch.x = cx
    brooch.y = beltY

end

--------------------------------------------------------------------------------
-- HENSHIN SOUND
--------------------------------------------------------------------------------

henshinSound = audio.loadSound("henshin.mp3")

--------------------------------------------------------------------------------
-- BUTTON EVENT
--------------------------------------------------------------------------------

local function handleButtonEvent(event)

    if event.phase == "ended" then

        -- Play Henshin sound
        if henshinSound then
            audio.play(henshinSound)
        end

        -- Random Rider
        randomCard()

    end

    return true

end

--------------------------------------------------------------------------------
-- INVISIBLE BUTTON
-- Touch area at the center of Decade belt
--------------------------------------------------------------------------------

if brooch then

    myBtn = widget.newButton({

        x = brooch.x,
        y = brooch.y,

        width = brooch.width * brooch.xScale * 0.23,
        height = brooch.height * brooch.yScale * 0.58,

        label = "",

        onEvent = handleButtonEvent,

        shape = "rect",

        fillColor = {
            default = {1, 1, 1, 0},
            over = {1, 1, 1, 0}
        },

        strokeColor = {
            default = {1, 1, 1, 0},
            over = {1, 1, 1, 0}
        }

    })

end

--------------------------------------------------------------------------------
-- INITIAL RIDER
--------------------------------------------------------------------------------

randomCard()

--------------------------------------------------------------------------------
-- END
--------------------------------------------------------------------------------
