-- Options.lua
-- The settings page under Options > AddOns > JunkDrop. /jd options and a right-click on the LDB
-- item open it too.

local _, JD = ... -- Addon name and the table shared between this addon's files.

local Frame = CreateFrame("Frame", "JunkDropOptionsFrame") -- The page the game shows.
local Content -- The scrolling sheet the controls sit on, built the first time the page is shown.
local Skin -- EllesmereUI's skinning facade, set only when that addon is installed and skinning is on.
local Syncs = {} -- One function per control, each re-reading its setting.

local function SyncAll()
  for _, Sync in ipairs(Syncs) do
    Sync()
  end
end

-- After a reset, so an open page shows the defaults. With no controls built, Syncs is empty.
JD.SyncOptions = SyncAll

-- Hand the controls to EllesmereUI so they follow the player's chosen theme. The page around them
-- belongs to the game's settings panel. EllesmereUI calls the registered function at login,
-- usually before the controls exist, so ApplySkin also runs when they are built.
local function ApplySkinTo(S)
  for _, Button in ipairs(Frame.CheckButtons) do
    S.Checkbox(Button)
  end
  S.Button(Frame.ResetButton)
  S.Button(Frame.TestButton)
  S.EditBox(Frame.FilterBox)
  S.ScrollBar(Frame.Scroll.ScrollBar) -- Last, so a failure here leaves everything else themed.
end

local function ApplySkin()
  if not (Skin and Content) then
    return
  end
  -- EllesmereUI's skin functions are outside code. If one fails, report it through the normal
  -- error handler but still let the page open, just unthemed.
  local Ok, Err = pcall(ApplySkinTo, Skin)
  if not Ok then
    geterrorhandler()(Err)
  end
end

JD.OnSkin(function(S)
  Skin = S
  ApplySkin()
end)

local function AddHeader(Text, Y)
  local Header = Content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  Header:SetPoint("TOPLEFT", 16, Y)
  Header:SetText(Text)
end

local function NewCheckButton(Text, X, Y)
  local Button = CreateFrame("CheckButton", nil, Content, "UICheckButtonTemplate")
  Button:SetSize(24, 24)
  Button:SetPoint("TOPLEFT", X, Y)
  -- The template's own label is named differently across clients, so draw a label of our own.
  local Label = Content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  Label:SetPoint("LEFT", Button, "RIGHT", 2, 0)
  Label:SetText(Text)
  tinsert(Frame.CheckButtons, Button)
  return Button
end

-- A single on/off setting. X is the left edge, 16 unless several sit in one row.
local function AddToggle(Key, Text, Y, X)
  local Button = NewCheckButton(Text, X or 16, Y)
  Button:SetScript("OnClick", function(self)
    JD.Set(Key, self:GetChecked() and true or false)
  end)
  tinsert(Syncs, function()
    Button:SetChecked(JD.Get(Key))
  end)
end

-- A pick-one setting drawn as a row of check boxes, so it needs no dropdown template.
-- Step is the distance between choices, 130 unless the labels are long.
local function AddChoice(Key, Title, Choices, Y, Step)
  local TitleText = Content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  TitleText:SetPoint("TOPLEFT", 16, Y - 5)
  TitleText:SetText(Title)
  for Index, Choice in ipairs(Choices) do
    local Button = NewCheckButton(Choice.Text, 110 + (Index - 1) * (Step or 130), Y)
    Button:SetScript("OnClick", function()
      JD.Set(Key, Choice.Value)
      SyncAll() -- Re-check the row so a click on the chosen option cannot un-check it.
    end)
    tinsert(Syncs, function()
      Button:SetChecked(JD.Get(Key) == Choice.Value)
    end)
  end
end

-- Used only if a client lacks the global quality names.
local QualityFallbackNames = { [0] = "Poor", "Common", "Uncommon", "Rare", "Epic" }

local function Build()
  Frame.Scroll = CreateFrame("ScrollFrame", nil, Frame, "UIPanelScrollFrameTemplate")
  Frame.Scroll:SetPoint("TOPLEFT", 0, -4)
  Frame.Scroll:SetPoint("BOTTOMRIGHT", -28, 4) -- Leaves room for the scroll bar.
  Content = CreateFrame("Frame", nil, Frame.Scroll)
  Content:SetWidth(520) -- The height is set once the rows are laid out.
  Frame.Scroll:SetScrollChild(Content)
  Frame.CheckButtons = {}

  local Title = Content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  Title:SetPoint("TOPLEFT", 16, -10)
  Title:SetText("JunkDrop")
  local Note = Content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  Note:SetPoint("LEFT", Title, "RIGHT", 12, 0)
  Note:SetTextColor(.7, .7, .7)
  Note:SetText("Deletes items. It does not sell them.")

  local Y = -36 -- Each row below sits at Y; Y then moves down by the row's height.

  AddHeader("What can be deleted", Y)
  Y = Y - 22
  for Quality = 0, 4 do
    local Name = _G["ITEM_QUALITY" .. Quality .. "_DESC"] or QualityFallbackNames[Quality]
    local Color = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[Quality]
    if Color and type(Color.hex) == "string" and string.sub(Color.hex, 1, 2) == "|c" then
      Name = Color.hex .. Name .. "|r"
    end
    AddToggle("Include" .. Quality, Name, Y, 16 + Quality * 96)
  end
  Y = Y - 30
  AddChoice("Order", "Delete order", {
    { Value = "quality", Text = "Lowest quality first" },
    { Value = "price", Text = "Cheapest price first" },
  }, Y, 190)
  Y = Y - 30
  local Warning = Content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  Warning:SetPoint("TOPLEFT", 16, Y)
  Warning:SetWidth(488)
  Warning:SetJustifyH("LEFT")
  Warning:SetTextColor(1, .5, .5)
  Warning:SetText("Quest items are never picked, and neither are items better than Poor that have no vendor price. Try \"/jd list\" first to see what would go.")
  Y = Y - 40

  AddHeader("Never delete", Y)
  Y = Y - 22
  local FilterBox = CreateFrame("EditBox", nil, Content, "InputBoxTemplate")
  FilterBox:SetSize(370, 22)
  FilterBox:SetPoint("TOPLEFT", 22, Y)
  FilterBox:SetAutoFocus(false)
  FilterBox:SetMaxLetters(255)
  FilterBox:SetScript("OnEnterPressed", FilterBox.ClearFocus)
  FilterBox:SetScript("OnEscapePressed", function(self)
    self:SetText(JD.Get("Protect")) -- Escape means "never mind": put back what is saved.
    self:ClearFocus()
  end)
  FilterBox:SetScript("OnEditFocusLost", function(self)
    JD.Set("Protect", self:GetText())
  end)
  tinsert(Syncs, function()
    FilterBox:SetText(JD.Get("Protect"))
  end)
  Frame.FilterBox = FilterBox

  local TestButton = CreateFrame("Button", nil, Content, "UIPanelButtonTemplate")
  TestButton:SetSize(80, 22)
  TestButton:SetPoint("LEFT", FilterBox, "RIGHT", 10, 0)
  TestButton:SetText("Test")
  TestButton:SetScript("OnClick", function()
    FilterBox:ClearFocus() -- Leaving the box saves what was typed.
    JD.TestFilter(FilterBox:GetText())
  end)
  Frame.TestButton = TestButton
  Y = Y - 28

  local Hint = Content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  Hint:SetPoint("TOPLEFT", 16, Y)
  Hint:SetWidth(488)
  Hint:SetJustifyH("LEFT")
  Hint:SetTextColor(.7, .7, .7)
  Hint:SetText("Items whose name contains any of these words are never deleted, whatever their quality. Separate words with commas, for example: knife, fishing pole, bag. Test lists what matches in your bags now.")
  Y = Y - 40

  AddHeader("Bar and tooltip text", Y)
  Y = Y - 22
  AddChoice("Label", "Label", {
    { Value = "full", Text = "JunkDrop" },
    { Value = "short", Text = "JD" },
    { Value = "none", Text = "None" },
  }, Y)
  Y = Y - 30
  AddToggle("Dots", "Show a colored dot for each quality that can be deleted", Y)
  Y = Y - 30
  AddChoice("Show", "Show on bar", {
    { Value = "both", Text = "Name and value" },
    { Value = "value", Text = "Value only" },
    { Value = "name", Text = "Name only" },
  }, Y)
  Y = Y - 30
  AddToggle("ShowCount", "Show the stack size, such as x3", Y)
  Y = Y - 30
  AddChoice("Coins", "Coins", {
    { Value = "icons", Text = "Icons" },
    { Value = "letters", Text = "Letters (g s c)" },
  }, Y)
  Y = Y - 30
  AddChoice("TooltipRows", "Tooltip rows", {
    { Value = 3, Text = "3" },
    { Value = 5, Text = "5" },
    { Value = 10, Text = "10" },
  }, Y)
  Y = Y - 36

  AddHeader("Behavior", Y)
  Y = Y - 22
  AddToggle("ConfirmClick", "Ask before deleting a Poor item when I click the bar item", Y)
  Y = Y - 30
  AddToggle("ConfirmHigher", "Always ask before deleting anything better than Poor", Y)
  Y = Y - 30
  AddToggle("ReportDrops", "Print each deleted item in chat", Y)
  Y = Y - 30
  AddToggle("Glow", "Glow the next item to delete when my bags are open (EllesmereUI Bags)", Y)
  Y = Y - 30
  AddToggle("LootNote", "When my bags are full, advise on each loot item beside the loot window", Y)
  Y = Y - 30
  AddToggle("LootDrop", "Include a button on that note that deletes the suggested items", Y)
  Y = Y - 30

  Content:SetHeight(-Y + 40) -- Leaves room for the reset button.

  Frame.ResetButton = CreateFrame("Button", nil, Content, "UIPanelButtonTemplate")
  Frame.ResetButton:SetSize(140, 22)
  Frame.ResetButton:SetPoint("BOTTOMRIGHT", -14, 12)
  Frame.ResetButton:SetText("Reset to defaults")
  Frame.ResetButton:SetScript("OnClick", function()
    JD.ConfirmReset() -- It asks first; confirming calls JD.Reset, which refreshes this page.
  end)

  ApplySkin()
end

Frame:Hide() -- New frames start out visible, and OnShow must fire the first time.
Frame:SetScript("OnShow", function()
  if not Content then
    Build()
  end
  SyncAll()
end)
Frame:SetScript("OnHide", function()
  if Frame.FilterBox then
    Frame.FilterBox:ClearFocus() -- Saves words still being typed when the panel is closed.
  end
end)

local Category = Settings.RegisterCanvasLayoutCategory(Frame, "JunkDrop")
Settings.RegisterAddOnCategory(Category)

function JD.OpenOptions()
  if InCombatLockdown() then -- The game does not let an addon open its settings panel in combat.
    JD.Say("The options can't be opened in combat. Try again when the fight is over.")
    return
  end
  Settings.OpenToCategory(Category:GetID())
end
