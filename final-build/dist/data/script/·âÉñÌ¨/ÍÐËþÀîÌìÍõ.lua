--description:npc
--author: zhujialiang
--date:2005/4/13
SUIPIAN_GESHU = 250

function  main()
		local tasks={
									{"§ãng s¸ch","renwu1";show=0},
									{"NhËn th­ tÞch","renwu2";show=0}
								}
		if (GetLevel() >= 15 and IsTongMember()~=0) then
			tasks[1].show=1
		end
		if (IsTongMaster() ~= 0) then
			tasks[2].show=1
		end
		SayTask("Lý TÞnh chÝnh lµ ta. Linh Lung th¸p còng lµ cña ta!",tasks)
end;

function renwu1()
	if (IsTongMember()~=0) then
		if(FindAValidIBItem(8,193,5,0)~=0) then
			MsgBox("NÕu l·nh ®Þa cña ng­¬i gãp ®ñ <color=green>m¶nh s¸ch ch­ hÇu<color> ta sÏ gióp ®ãng s¸ch giao cho l·nh chóa. HiÖn l·nh ®Þa cña ng­¬i gãp ®­îc <color=green>"..GetTongTask(1).."<color> m¶nh.","renwu1_yes","no")
		else
			Talk(1,"no","Ng­¬i kh«ng mang m¶nh s¸ch ch­ hÇu. HiÖn l·nh ®Þa cña ng­¬i gãp ®­îc <color=green>"..GetTongTask(1).."<color> m¶nh.")
		end
	else
		Talk(1,"no","Ng­¬i ch­a gia nhËp l·nh ®Þa.")
	end
end

function renwu1_yes()
	if (IsTongMember()~=0) then
		local i=FindAValidIBItem(8,193,5,0)
		if(i~=0) then
			local today = floor(SystemTime()/86400)
			if(GetTask(892) ~= today)then
				SetTask(892, today)
				AddOwnExp(GetLevel()*5000)
			end
			CostIBItem(i)
			local count = GetTongTask(1)+1
			SetTongTask(1, count)
			AddTongContri(1)
			Msg2TongMember(GetName().."Gióp Lý TÞnh t×m m¶nh s¸ch ch­ hÇu.")
			Talk(1,"no","L·nh ®Þa ng­¬i thèng kª ®­îc <color=green>"..count.."<color> m¶nh.")
		else
			Talk(1,"no","Ng­¬i kh«ng mang m¶nh s¸ch ch­ hÇu.")
		end
	else
		Talk(1,"no","Ng­¬i ch­a gia nhËp l·nh ®Þa.")
	end
end

function renwu2()
	if (IsTongMaster()~=0) then
		local count=GetTongTask(1)
		if (count >= SUIPIAN_GESHU ) then
			local buttons = {
												{"S¸ch ch­ hÇu (chuyÓn)","renwu2_1";show=1},
												{"S¸ch ch­ hÇu (hîp)","renwu2_2";show=1}
											}
			SayTask("§æi s¸ch ch­ hÇu (chuyÓn) tèn <color=green>"..SUIPIAN_GESHU.."<color> m¶nh, ®æi s¸ch ch­ hÇu (hîp) tèn <color=green>"..SUIPIAN_GESHU.."<color> m¶nh, ng­¬i muèn ®æi s¸ch nµo? HiÖn l·nh ®Þa ng­¬i thèng kª ®­îc <color=green>"..count.."<color> m¶nh.",buttons)
		else
			Talk(1,"no","HiÖn l·nh ®Þa ng­¬i kh«ng ®ñ sè l­îng"..SUIPIAN_GESHU.."m¶nh.")
		end
	else
		Talk(1,"no","Ng­¬i kh«ng ph¶i l·nh chóa.")
	end
end

function renwu2_1()
	if (IsTongMaster()~=0) then
		local count=GetTongTask(1)
		if (count >= SUIPIAN_GESHU ) then
			SetTongTask(1,GetTongTask(1)-SUIPIAN_GESHU )
			AddNormalItem(3,60,0,0,0,0)
			Talk(1,"no","Ng­¬i nhËn ®­îc s¸ch ch­ hÇu (chuyÓn).")
		else
			Talk(1,"no","HiÖn l·nh ®Þa ng­¬i kh«ng ®ñ sè l­îng"..SUIPIAN_GESHU.."m¶nh.")
		end
	else
		Talk(1,"no","Ng­¬i kh«ng ph¶i l·nh chóa.")
	end
end

function renwu2_2()
	if (IsTongMaster()~=0) then
		local count=GetTongTask(1)
		if (count >= SUIPIAN_GESHU ) then
			SetTongTask(1,GetTongTask(1)-SUIPIAN_GESHU )
			AddNormalItem(3,61,0,0,0,0)
			Talk(1,"no","Ng­¬i nhËn ®­îc s¸ch ch­ hÇu (hîp).")
		else
			Talk(1,"no","HiÖn l·nh ®Þa ng­¬i kh«ng ®ñ sè l­îng"..SUIPIAN_GESHU.."m¶nh.")
		end
	else
		Talk(1,"no","Ng­¬i kh«ng ph¶i l·nh chóa.")
	end
end

function  no()
	CloseDialog()
end;
