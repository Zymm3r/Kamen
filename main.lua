-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

-- Your code here
local widget = require("widget")
local myTxt, myBtn
local card, options
local cx, cy

local function loadTextListener(event)
 if (not event.isError) then
  myTxt.text = event.response
 end
end

local function loadImageListener(event)
 if (not event.isError) then
  if (imgCard) then
   imgCard:removeSelf()
   imgCard = nil
  end     
  imgCard = display.newImage(
   event.response.filename, 
   event.response.baseDirectory, 
   cx, 130
  )
 end
end

local function randomCard()
 card = math.random(1, 78)
 network.download(
  "https://raw.githubusercontent.com/zorkia/tarot/main/" .. card .. ".jpg",
  "GET",
  loadImageListener,
  {},
  card .. ".png",
  system.TemporaryDirectory
 )

 network.request(
  "https://raw.githubusercontent.com/zorkia/tarot/main/" .. card .. ".txt",
  "GET",
  loadTextListener
 )    
end

local function handleButtonEvent(event)
 if (event.phase == "ended") then
  randomCard()
 end
end

cx = display.contentCenterX
cy = display.contentCenterY

------- Image
imgCard = display.newImage("1.png", cx, 130)

------- Text
options = {
 text = "ขอให้คุณตั้งสมาธิแล้วใช้มือซ้ายแตะปุ่ม \"ทำนาย\" ไพ่ทาโรต์จะเปิดเผยความลับเกี่ยวกับชีวิตของคุณให้ทราบ",
 x = cx,
 y = cy + 70,
 width = display.contentWidth - 50,
 font = native.systemFont,   
 fontSize = 16,
 align = "center"    
}       
myTxt = display.newText(options)

------- Button
myBtn = widget.newButton(
 {
  x = cx, 
  y = 420,
  width = 150,
  height = 40,
  label = "ทำนาย",
  onEvent = handleButtonEvent,
  shape = "roundedRect",
  cornerRadius = 5,
  labelColor = {default = {0, 0, 0}, over = {0, 0, 0}},
  fillColor = {default = {1, 1, 1, 0.8}, over = {1, 1, 1, 0.2}},
 }
)