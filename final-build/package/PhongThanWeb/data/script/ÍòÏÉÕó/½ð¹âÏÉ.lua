--description: ½ğ¹â
--author: yichuan
--date: 2005/2/28

function OnDeath()
	AddNormalItem(3,69,0,0,0,0)
	--²»»áÓĞÀ¶¹Ö
	w,x,y=GetWorldPos()
	if(GetTeam()~=0)then
		-- ÓĞ¶ÓÎé(°üÀ¨Ö»ÓĞ×Ô¼ºÒ»¸öÈËµÄ)
		local oldPlayer=PlayerIndex
		local membercount=GetTeamSize()
		-- ±éÀú¶ÓÖĞ¶ÓÔ±
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			calc_task(w)
		end
		PlayerIndex=oldPlayer
	else
		-- ÎŞ¶ÓÎé
		calc_task(w)
	end;
end;

function calc_task(w1)
	w,x,y=GetWorldPos()
	if(w==w1)then
		local today=floor(SystemTime()/86400)
		if(today==GetTask(409))then
			local task=GetTask(408)
			if(task==7)then
				SetTask(407,0)
				SetTask(408,100000)
				Msg2Player("B¹n ®· hoµn thµnh nhiÖm vô h¹ ®­îc ThiÕt Kinh ThÇn")
				TopMessage("B¹n ®· hoµn thµnh nhiÖm vô h¹ ®­îc ThiÕt Kinh ThÇn")
			elseif(GetByte(task,1)==8)then
				local count1=GetBit(task,16)
				local count2=GetBit(task,17)
				local count3=GetBit(task,18)
				local count4=GetBit(task,19)
				local str=""
				if(count4==0)then
					SetTask(408,SetBit(task,19,1))
					str=str.."B¹n ®· h¹ ThiÕt Kinh ThÇn"
					count4=1
				else
					str=str.."B¹n ®· h¹ ThiÕt Kinh ThÇn,"
				end
				local count=count1+count2+count3+count4
				if(count<4)then
					str=str.."Cßn ph¶i giÕt thªm "..(4-count).."tªn ®Çu lÜnh."
				else
					str=str.."B¹n ®· h¹ ®­îc tÊt c¶ ®Çu lÜnh, hoµn thµnh nhiÖm vô"
					SetTask(407,0)
					SetTask(408,100000)
				end
				Msg2Player(str)
				TopMessage(str)
			end
		else
			SetTask(407,0)
			SetTask(408,0)
			TopMessage("NhiÖm vô V¹n Tiªn trËn ®· qu¸ h¹n")
			Msg2Player("NhiÖm vô V¹n Tiªn trËn ®· qu¸ h¹n")
		end
	end
end
