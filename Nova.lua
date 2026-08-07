local NovaUI = {}
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Player = Players.LocalPlayer

local Themes = {

	Dark = {
		Background = Color3.fromRGB(25,25,28),
		Secondary = Color3.fromRGB(35,35,40),
		Accent = Color3.fromRGB(0,170,255),
		Text = Color3.fromRGB(255,255,255)
	},

	Light = {
		Background = Color3.fromRGB(240,240,240),
		Secondary = Color3.fromRGB(220,220,220),
		Accent = Color3.fromRGB(0,120,255),
		Text = Color3.fromRGB(20,20,20)
	},

	Forest = {
		Background = Color3.fromRGB(43, 38, 31),
		Secondary  = Color3.fromRGB(63, 56, 45),
		Accent     = Color3.fromRGB(102, 138, 74),
		Text       = Color3.fromRGB(238, 232, 210)
	}

}

local Theme = Themes.Dark


function NovaUI:CreateWindow(config)

	config = config or {}

	local Gui = Instance.new("ScreenGui")
	Gui.Name = "NovaUI"
	Gui.ResetOnSpawn = false
	Gui.Parent = Player:WaitForChild("PlayerGui")


	local Main = Instance.new("Frame")
	Main.BackgroundTransparency = 1
	Main.Size = UDim2.fromOffset(650,450)
	Main.Position = UDim2.new(.5,-325,.5,-225)
	Main.BackgroundColor3 = Theme.Background
	Main.BorderSizePixel = 0
	Main.Parent = Gui
	
	TweenService:Create(
		Main,
		TweenInfo.new(
			0.35,
			Enum.EasingStyle.Quart,
			Enum.EasingDirection.Out
		),
		{
			BackgroundTransparency = 0
		}
	):Play()


	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0,12)
	Corner.Parent = Main


	local Header = Instance.new("Frame")
	Header.Size = UDim2.new(1,0,0,45)
	Header.BackgroundColor3 = Theme.Secondary
	Header.Parent = Main
	
	

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1,-20,1,0)
	Title.Position = UDim2.fromOffset(15,0)
	Title.BackgroundTransparency = 1
	Title.Text = config.Title or "NovaUI V5"
	Title.TextColor3 = Theme.Text
	Title.TextSize = 20
	Title.Font = Enum.Font.GothamBold
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Header


	local dragging = false
	local dragStart
	local startPos


	Header.InputBegan:Connect(function(input)
		

		if input.UserInputType == Enum.UserInputType.MouseButton1 then

			dragging = true
			dragStart = input.Position
			startPos = Main.Position

		end

	end)


	UserInputService.InputChanged:Connect(function(input)

		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then

			local delta = input.Position - dragStart

			Main.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)

		end

	end)


	UserInputService.InputEnded:Connect(function(input)

		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end

	end)



	local Body = Instance.new("Frame")
	Body.Size = UDim2.new(1,0,1,-45)
	Body.Position = UDim2.fromOffset(0,45)
	Body.BackgroundTransparency = 1
	Body.Parent = Main


	local TabBar = Instance.new("Frame")
	TabBar.Size = UDim2.new(0,140,1,0)
	TabBar.BackgroundColor3 = Theme.Secondary
	TabBar.Parent = Body


	local TabLayout = Instance.new("UIListLayout")
	TabLayout.Padding = UDim.new(0,6)
	TabLayout.Parent = TabBar


	local Pages = Instance.new("Frame")
	Pages.Size = UDim2.new(1,-150,1,-10)
	Pages.Position = UDim2.fromOffset(145,5)
	Pages.BackgroundTransparency = 1
	Pages.Parent = Body


	local NotifyHolder = Instance.new("Frame")
	NotifyHolder.Size = UDim2.fromOffset(320,500)
	NotifyHolder.Position = UDim2.new(1,-330,0,20)
	NotifyHolder.BackgroundTransparency = 1
	NotifyHolder.Parent = Gui


	local NotifyLayout = Instance.new("UIListLayout")
	NotifyLayout.Padding = UDim.new(0,10)
	NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	NotifyLayout.Parent = NotifyHolder


	local Window = {}
	local ConfigData = {}
	
	function Window:AddCloseButton(callback)

		local Close = Instance.new("TextButton")
		Close.Size = UDim2.fromOffset(32,32)
		Close.Position = UDim2.new(1,-38,0.5,-16)
		Close.BackgroundTransparency = 1
		Close.Text = "✕"
		Close.TextColor3 = Theme.Text
		Close.TextSize = 18
		Close.Font = Enum.Font.GothamBold
		Close.Parent = Header

		Close.MouseButton1Click:Connect(function()
			if callback then
				callback()
			else
				Window:Destroy()
			end
		end)

		return Close
	end
	function Window:SetConfig(key,value)

		ConfigData[key]=value

	end
	function Window:ExportConfig()

		return HttpService:JSONEncode(ConfigData)

	end
	function Window:ImportConfig(data)

		local success,result = pcall(function()

			return HttpService:JSONDecode(data)

		end)


		if success then

			ConfigData=result

		end

	end
	function Window:SetTheme(name)

		if Themes[name] then

			Theme = Themes[name]


			Main.BackgroundColor3 = Theme.Background
			Header.BackgroundColor3 = Theme.Secondary
			TabBar.BackgroundColor3 = Theme.Secondary


			for _,obj in pairs(Gui:GetDescendants()) do

				if obj:IsA("TextLabel") 
					or obj:IsA("TextButton") then

					obj.TextColor3 = Theme.Text

				end


				if obj:IsA("Frame") then

					if obj.BackgroundColor3 ~= Color3.new(1,1,1) then
						obj.BackgroundColor3 = Theme.Background
					end

				end

			end

		end

	end
	UserInputService.InputBegan:Connect(function(input,gameProcessed)

		if gameProcessed then
			return
		end


		if input.KeyCode == Enum.KeyCode.RightShift then

			Window:Toggle()

		end

	end)
	
	local Closed = false


	function Window:Destroy()

		if Closed then
			return
		end

		Closed = true

		Gui:Destroy()

	end


	function Window:IsDestroyed()

		return Closed

	end


	local Visible = true

	function Window:Toggle()

		Visible = not Visible


		if Visible then

			Main.Visible = true

			Main.Size = UDim2.fromOffset(0,0)

			TweenService:Create(
				Main,
				TweenInfo.new(
					0.3,
					Enum.EasingStyle.Back
				),
				{
					Size = UDim2.fromOffset(650,450)
				}
			):Play()


		else

			TweenService:Create(
				Main,
				TweenInfo.new(0.25),
				{
					Size = UDim2.fromOffset(0,0)
				}
			):Play()


			task.wait(0.25)

			Main.Visible=false

		end

	end


	function Window:SetTitle(text)

		Title.Text = text

	end



	function Window:Notify(title,text,time)

		local Box = Instance.new("Frame")
		Box.Size = UDim2.fromOffset(300,80)
		Box.BackgroundColor3 = Theme.Secondary
		Box.Parent = NotifyHolder


		local Corner = Instance.new("UICorner")
		Corner.CornerRadius = UDim.new(0,10)
		Corner.Parent = Box


		local T = Instance.new("TextLabel")
		T.Size = UDim2.new(1,-20,0,30)
		T.Position = UDim2.fromOffset(10,5)
		T.BackgroundTransparency = 1
		T.Text = title or "提示"
		T.TextColor3 = Theme.Text
		T.TextSize = 18
		T.Font = Enum.Font.GothamBold
		T.TextXAlignment = Enum.TextXAlignment.Left
		T.Parent = Box


		local Msg = Instance.new("TextLabel")
		Msg.Size = UDim2.new(1,-20,0,35)
		Msg.Position = UDim2.fromOffset(10,38)
		Msg.BackgroundTransparency = 1
		Msg.Text = text or ""
		Msg.TextColor3 = Theme.Text
		Msg.TextSize = 14
		Msg.Font = Enum.Font.Gotham
		Msg.TextXAlignment = Enum.TextXAlignment.Left
		Msg.Parent = Box


		task.delay(time or 3,function()
			Box:Destroy()
		end)

	end
	function Window:AddTab(name)

		local Button = Instance.new("TextButton")
		Button.Size = UDim2.new(1,-10,0,38)
		Button.Position = UDim2.fromOffset(5,0)
		Button.BackgroundColor3 = Theme.Background
		Button.Text = name
		Button.TextColor3 = Theme.Text
		Button.TextSize = 16
		Button.Font = Enum.Font.Gotham
		Button.Parent = TabBar


		local ButtonCorner = Instance.new("UICorner")
		ButtonCorner.CornerRadius = UDim.new(0,8)
		ButtonCorner.Parent = Button


		local Page = Instance.new("ScrollingFrame")
		Page.Size = UDim2.new(1,0,1,0)
		Page.BackgroundTransparency = 1
		Page.Visible = false
		Page.ScrollBarThickness = 6
		Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Page.CanvasSize = UDim2.new(0,0,0,0)
		Page.Parent = Pages


		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0,8)
		Layout.Parent = Page


		Button.MouseButton1Click:Connect(function()

			for _,v in pairs(Pages:GetChildren()) do

				if v:IsA("ScrollingFrame") then
					v.Visible = false
				end

			end


			Page.Visible = true


			TweenService:Create(
				Page,
				TweenInfo.new(.2),
				{
					Position = UDim2.fromOffset(0,0)
				}
			):Play()

		end)



		local Tab = {}


		function Tab:AddSection(title)


			local SectionFrame = Instance.new("Frame")
			SectionFrame.Size = UDim2.new(1,-10,0,45)
			SectionFrame.BackgroundTransparency = 1
			SectionFrame.AutomaticSize = Enum.AutomaticSize.Y
			SectionFrame.Parent = Page

			local Layout = Instance.new("UIListLayout")
			Layout.Padding = UDim.new(0,6)
			Layout.Parent = SectionFrame

			local Section = Instance.new("Frame")
			Section.Size = UDim2.new(1,0,0,40)
			Section.BackgroundColor3 = Theme.Secondary
			Section.Parent = SectionFrame


			local Corner = Instance.new("UICorner")
			Corner.CornerRadius = UDim.new(0,8)
			Corner.Parent = Section


			local Label = Instance.new("TextLabel")

			Label.Size = UDim2.new(1,-20,1,0)
			Label.Position = UDim2.fromOffset(10,0)
			Label.BackgroundTransparency = 1
			Label.Text = title
			Label.TextColor3 = Theme.Text
			Label.TextSize = 18
			Label.Font = Enum.Font.GothamBold
			Label.TextXAlignment = Enum.TextXAlignment.Left
			Label.Parent = Section



			local SectionObject = {}



			function SectionObject:AddButton(text,callback)


				local Button = Instance.new("TextButton")

				Button.Size = UDim2.new(1,-10,0,40)
				Button.BackgroundColor3 = Theme.Background
				Button.Text = text or "Button"
				Button.TextColor3 = Theme.Text
				Button.TextSize = 16
				Button.Font = Enum.Font.Gotham
				Button.Parent = SectionFrame
				


				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0,8)
				Corner.Parent = Button


				Button.MouseButton1Click:Connect(function()


					TweenService:Create(
						Button,
						TweenInfo.new(.1),
						{
							Size = UDim2.new(.95,-10,0,38)
						}
					):Play()


					task.wait(.1)

					Button.Size = UDim2.new(1,-10,0,40)


					if callback then
						callback()
					end


				end)


			end


            
			function SectionObject:AddToggle(config)

				config = config or {}


				local State = config.Default == true


				local Box = Instance.new("Frame")

				Box.Size = UDim2.new(1,-10,0,45)
				Box.BackgroundColor3 = Theme.Background
				Box.Parent = SectionFrame


				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0,8)
				Corner.Parent = Box



				local Text = Instance.new("TextLabel")

				Text.Size = UDim2.new(.7,0,1,0)
				Text.Position = UDim2.fromOffset(15,0)
				Text.BackgroundTransparency = 1
				Text.Text = config.Text or "Toggle"
				Text.TextColor3 = Theme.Text
				Text.TextSize = 16
				Text.Font = Enum.Font.Gotham
				Text.TextXAlignment = Enum.TextXAlignment.Left
				Text.Parent = Box



				local Switch = Instance.new("TextButton")

				Switch.Size = UDim2.fromOffset(55,26)
				Switch.Position = UDim2.new(1,-70,.5,-13)
				Switch.Text = ""
				Switch.BackgroundColor3 = State and Theme.Accent or Color3.fromRGB(70,70,70)
				Switch.Parent = Box


				local SwitchCorner = Instance.new("UICorner")
				SwitchCorner.CornerRadius = UDim.new(1,0)
				SwitchCorner.Parent = Switch



				local Circle = Instance.new("Frame")

				Circle.Size = UDim2.fromOffset(22,22)
				Circle.Position = State and UDim2.fromOffset(30,2) or UDim2.fromOffset(3,2)
				Circle.BackgroundColor3 = Color3.new(1,1,1)
				Circle.Parent = Switch



				local CircleCorner = Instance.new("UICorner")
				CircleCorner.CornerRadius = UDim.new(1,0)
				CircleCorner.Parent = Circle



				Switch.MouseButton1Click:Connect(function()


					State = not State


					TweenService:Create(
						Switch,
						TweenInfo.new(.2),
						{
							BackgroundColor3 =
								State and Theme.Accent or Color3.fromRGB(70,70,70)
						}
					):Play()



					TweenService:Create(
						Circle,
						TweenInfo.new(.2),
						{
							Position =
								State and UDim2.fromOffset(30,2)
								or UDim2.fromOffset(3,2)
						}
					):Play()
					



					if typeof(config.Callback) == "function" then
						config.Callback(State)
					end


				end)

			end
			function SectionObject:AddSlider(config)

				config = config or {}

				local Value = config.Default or 0
				local Min = config.Min or 0
				local Max = config.Max or 100


				local Box = Instance.new("Frame")
				Box.Size = UDim2.new(1,-10,0,60)
				Box.BackgroundColor3 = Theme.Background
				Box.Parent = SectionFrame


				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0,8)
				Corner.Parent = Box


				local Label = Instance.new("TextLabel")
				Label.Size = UDim2.new(1,-20,0,25)
				Label.Position = UDim2.fromOffset(10,5)
				Label.BackgroundTransparency = 1
				Label.Text = (config.Text or "Slider").." : "..Value
				Label.TextColor3 = Theme.Text
				Label.TextSize = 16
				Label.Font = Enum.Font.Gotham
				Label.TextXAlignment = Enum.TextXAlignment.Left
				Label.Parent = Box


				local Bar = Instance.new("Frame")
				Bar.Size = UDim2.new(.9,0,0,8)
				Bar.Position = UDim2.new(.05,0,0,40)
				Bar.BackgroundColor3 = Color3.fromRGB(70,70,70)
				Bar.Parent = Box


				local Fill = Instance.new("Frame")
				Fill.Size = UDim2.new(
					(Value-Min)/(Max-Min),
					0,
					1,
					0
				)
				Fill.BackgroundColor3 = Theme.Accent
				Fill.Parent = Bar


				local dragging = false


				Bar.InputBegan:Connect(function(input)

					if input.UserInputType == Enum.UserInputType.MouseButton1 then

						dragging=true

					end

				end)



				UserInputService.InputEnded:Connect(function(input)

					if input.UserInputType == Enum.UserInputType.MouseButton1 then

						dragging=false

					end

				end)



				UserInputService.InputChanged:Connect(function(input)

					if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then

						local percent =
							math.clamp(
								(input.Position.X-Bar.AbsolutePosition.X)
								/Bar.AbsoluteSize.X,
								0,
								1
							)


						Value = math.floor(
							Min+(Max-Min)*percent
						)


						Fill.Size = UDim2.new(percent,0,1,0)

						Label.Text =
							(config.Text or "Slider").." : "..Value


						if config.Callback then
							config.Callback(Value)
						end

					end

				end)


			end



			function SectionObject:AddTextbox(config)

				config=config or {}


				local Box=Instance.new("TextBox")

				Box.Size=UDim2.new(1,-10,0,40)
				Box.BackgroundColor3=Theme.Background
				Box.TextColor3=Theme.Text
				Box.PlaceholderText=config.Placeholder or "输入"
				Box.Text=""
				Box.TextSize=16
				Box.Font=Enum.Font.Gotham
				Box.Parent= SectionFrame


				local Corner=Instance.new("UICorner")
				Corner.CornerRadius=UDim.new(0,8)
				Corner.Parent=Box


				Box.FocusLost:Connect(function()

					if config.Callback then

						config.Callback(Box.Text)

					end

				end)

			end




			function SectionObject:AddDropdown(config)

				config=config or {}

				local Open=false


				local Button=Instance.new("TextButton")

				Button.Size=UDim2.new(1,-10,0,40)
				Button.BackgroundColor3=Theme.Background
				Button.Text=config.Text or "Dropdown"
				Button.TextColor3=Theme.Text
				Button.TextSize=16
				Button.Font=Enum.Font.Gotham
				Button.Parent= SectionFrame



				local Corner=Instance.new("UICorner")
				Corner.CornerRadius=UDim.new(0,8)
				Corner.Parent=Button



				local List=Instance.new("Frame")

				List.Size=UDim2.new(1,-10,0,0)
				List.BackgroundColor3=Theme.Secondary
				List.ClipsDescendants=true
				List.Parent= SectionFrame



				local Layout=Instance.new("UIListLayout")
				Layout.Parent=List



				for _,v in pairs(config.Options or {}) do


					local Option=Instance.new("TextButton")

					Option.Size=UDim2.new(1,0,0,35)
					Option.Text=v
					Option.TextColor3=Theme.Text
					Option.BackgroundColor3=Theme.Background
					Option.Parent=List



					Option.MouseButton1Click:Connect(function()

						Button.Text =
							(config.Text or "Dropdown")..
							" : "..v


						if config.Callback then
							config.Callback(v)
						end

						Open=false
						List.Size=UDim2.new(1,-10,0,0)

					end)


				end



				Button.MouseButton1Click:Connect(function()

					Open=not Open


					if Open then

						List.Size=
							UDim2.new(
								1,-10,
								0,
								#(config.Options or {})*35
							)

					else

						List.Size=UDim2.new(1,-10,0,0)

					end


				end)


			end




			function SectionObject:AddKeybind(config)

				config=config or {}


				local Key=config.Default or Enum.KeyCode.E


				local Button=Instance.new("TextButton")

				Button.Size=UDim2.new(1,-10,0,40)
				Button.BackgroundColor3=Theme.Background
				Button.Text=
					(config.Text or "Keybind")
					.." : "
					..Key.Name

				Button.TextColor3=Theme.Text
				Button.TextSize=16
				Button.Font=Enum.Font.Gotham
				Button.Parent=SectionFrame



				local listening=false


				Button.MouseButton1Click:Connect(function()

					listening=true
					Button.Text="按键中..."

				end)



				UserInputService.InputBegan:Connect(function(input)

					if listening then

						Key=input.KeyCode

						Button.Text=
							(config.Text or "Keybind")
							.." : "
							..Key.Name


						listening=false


						if config.Callback then
							config.Callback(Key)
						end

					elseif input.KeyCode==Key then

						if config.Callback then
							config.Callback(Key)
						end

					end

				end)


			end
			function SectionObject:AddLabel(text)

				local Label = Instance.new("TextLabel")

				Label.Size = UDim2.new(1,-10,0,35)
				Label.BackgroundColor3 = Theme.Background
				Label.Text = text or "Label"
				Label.TextColor3 = Theme.Text
				Label.TextSize = 16
				Label.Font = Enum.Font.Gotham
				Label.TextXAlignment = Enum.TextXAlignment.Left
				Label.Parent =  SectionFrame


				local Padding = Instance.new("UIPadding")
				Padding.PaddingLeft = UDim.new(0,10)
				Padding.Parent = Label


				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0,8)
				Corner.Parent = Label


				return Label

			end
			function SectionObject:AddParagraph(title,text)

				local Box = Instance.new("Frame")

				Box.Size = UDim2.new(1,-10,0,80)
				Box.BackgroundColor3 = Theme.Background
				Box.Parent = SectionFrame


				local Corner = Instance.new("UICorner")
				Corner.CornerRadius = UDim.new(0,8)
				Corner.Parent = Box



				local Title = Instance.new("TextLabel")

				Title.Size = UDim2.new(1,-20,0,25)
				Title.Position = UDim2.fromOffset(10,5)
				Title.BackgroundTransparency = 1
				Title.Text = title or "标题"
				Title.TextColor3 = Theme.Text
				Title.TextSize = 17
				Title.Font = Enum.Font.GothamBold
				Title.TextXAlignment = Enum.TextXAlignment.Left
				Title.Parent = Box



				local Text = Instance.new("TextLabel")

				Text.Size = UDim2.new(1,-20,0,40)
				Text.Position = UDim2.fromOffset(10,32)
				Text.BackgroundTransparency = 1
				Text.Text = text or ""
				Text.TextColor3 = Theme.Text
				Text.TextSize = 14
				Text.Font = Enum.Font.Gotham
				Text.TextWrapped = true
				Text.TextXAlignment = Enum.TextXAlignment.Left
				Text.Parent = Box


				return Box

			end
			function SectionObject:AddDivider()

				local Line = Instance.new("Frame")

				Line.Size = UDim2.new(1,-20,0,1)
				Line.BackgroundColor3 = Color3.fromRGB(80,80,80)
				Line.Parent = Page


				return Line

			end


			return SectionObject

		end


		return Tab

	end


	return Window

end

return NovaUI
