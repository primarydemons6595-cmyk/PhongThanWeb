--description: Éñ±®
--author: yichuan
--date: 2004/6/10

function main(sel)
	tasks = 
	{
		{"V¹n Tiªn trËn","renwu1";show=0}
	}
	local i=random(1,17)
	local beiwen=0
	if(i==1)then
			beiwen=10302
	elseif(i==2)then
			beiwen=10303
	elseif(i==3)then
			beiwen=10304
	elseif(i==4)then
			beiwen=10305
	elseif(i==5)then
			beiwen=10306
	elseif(i==6)then
			beiwen=10307
	elseif(i==7)then
			beiwen=10308
	elseif(i==8)then
			beiwen=10309
	elseif(i==9)then
			beiwen=10310
	elseif(i==10)then
			beiwen=10311
	elseif(i==11)then
			beiwen=10312
	elseif(i==12)then
			beiwen=10313
	elseif(i==13)then
			beiwen=10314
	elseif(i==14)then
			beiwen=10315
	elseif(i==15)then
			beiwen=10316
	elseif(i==16)then
			beiwen=10317
	elseif(i==17)then
			beiwen=10318
	end;
	SayTask(beiwen,tasks)
end;

function no()
		CloseDialog()
end;
-----------------
function   renwu1()
	idx = SubWorldID2Idx(70); -- È·±£µØÍ¼ÔÚÕâÌ¨·þÎñÆ÷
	if (idx == -1) then 
		return
	end;
	SubWorld = idx; -- ÈÎÎñ¿ªÆô±ØÐèµÄ±äÁ¿
		if (GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then
				Talk(1,"no","Tr¹ng th¸i cña ng­¬i hiÖn giê kh«ng thÓ vµo V¹n Tiªn trËn.")
		elseif(GetLevel()<=90)then
				Talk(1,"no","§¼ng cÊp cña ng­¬i kh«ng ®ñ ®Ó vµo V¹n Tiªn trËn (Phong) khiªu chiÕn víi Th«ng Thiªn gi¸o chñ, ng­¬i cã thÓ tu luyÖn ë trËn kh¸c.")
		elseif(HaveNormalItem(3,65,0,0)>=1)or(GetTask(421)==GetMissionV(1))then
				MsgBox("Ng­¬i muèn ®Õn V¹n Tiªn trËn (Phong) khiªu chiÕn víi Th«ng Thiªn gi¸o chñ?","yes_wxz","no")
		else
				Talk(1,"no","NÕu cã Phong Linh phï, ta sÏ ®­a ng­¬i vµo V¹n Tiªn trËn (Phong) khiªu chiÕn víi Th«ng Thiªn gi¸o chñ.")
		end;
end;

function  yes_wxz()
		idx = SubWorldID2Idx(70); -- È·±£µØÍ¼ÔÚÕâÌ¨·þÎñÆ÷
		if (idx == -1) then 
			return
		end;
		SubWorld = idx; -- ÈÎÎñ¿ªÆô±ØÐèµÄ±äÁ¿
	if(GetGlobalValue(4)==1)and(GetMSPlayerCount(4,1)<50)and(GetTask(421)~=GetMissionV(1))then

		DelNormalItem(3,65,0,0)
		DelHandItem(3,66,0,0)
		DelHandItem(3,67,0,0)
		DelHandItem(3,68,0,0)
		DelHandItem(3,69,0,0)
			for i=1,60 do
				if(HaveNormalItem(3,66,0,0)>=1)then
							DelNormalItem(3,66,0,0)
				elseif(HaveNormalItem(3,67,0,0)>=1)then
							DelNormalItem(3,67,0,0)	
				elseif(HaveNormalItem(3,68,0,0)>=1)then
							DelNormalItem(3,68,0,0)
				elseif(HaveNormalItem(3,69,0,0)>=1)then
							DelNormalItem(3,69,0,0)
				else
							break;
				end;
			end;
	
		SetFightState(0)
		AddMSPlayer(4,1)
		SetLogoutRV(1)
		SetTask(421,GetMissionV(1))
		local pos = 
		{
			{x=1671,y=3035},
			{x=1525,y=3144},
			{x=1592,y=3387},
			{x=1786,y=3269}
		}
		local sel=random(1,5)
		NewWorld(70,pos[sel].x,pos[sel].y)
		StopUsePills()
		Msg2Player("Tr¹ng th¸i tu luyÖn tù ®éng t¾t!")
		CloseDialog()
	elseif(GetGlobalValue(4)==1)and(GetMSPlayerCount(4,1)<55)and(GetTask(421)==GetMissionV(1))then
		DelHandItem(3,66,0,0)
		DelHandItem(3,67,0,0)
		DelHandItem(3,68,0,0)
		DelHandItem(3,69,0,0)
			for i=1,60 do
				if(HaveNormalItem(3,66,0,0)>=1)then
							DelNormalItem(3,66,0,0)
				elseif(HaveNormalItem(3,67,0,0)>=1)then
							DelNormalItem(3,67,0,0)
				elseif(HaveNormalItem(3,68,0,0)>=1)then
							DelNormalItem(3,68,0,0)
				elseif(HaveNormalItem(3,69,0,0)>=1)then
							DelNormalItem(3,69,0,0)
				else
							break;
				end;
			end;
		SetFightState(0)
		AddMSPlayer(4,1)
		SetLogoutRV(1)
		SetTask(421,GetMissionV(1))
		local pos = 
		{
			{x=1671,y=3035},
			{x=1525,y=3144},
			{x=1592,y=3387},
			{x=1786,y=3269}
		}
		local sel=random(1,5)
		NewWorld(70,pos[sel].x,pos[sel].y)
		StopUsePills()
		Msg2Player("Tr¹ng th¸i tu luyÖn tù ®éng t¾t!")
		CloseDialog()
	elseif(GetGlobalValue(4)==2)and(GetMSPlayerCount(4,1)<55)and(GetTask(421)==GetMissionV(1))then
		DelHandItem(3,66,0,0)
		DelHandItem(3,67,0,0)
		DelHandItem(3,68,0,0)
		DelHandItem(3,69,0,0)
			for i=1,60 do
				if(HaveNormalItem(3,66,0,0)>=1)then
							DelNormalItem(3,66,0,0)
				elseif(HaveNormalItem(3,67,0,0)>=1)then
							DelNormalItem(3,67,0,0)
				elseif(HaveNormalItem(3,68,0,0)>=1)then
							DelNormalItem(3,68,0,0)
				elseif(HaveNormalItem(3,69,0,0)>=1)then
							DelNormalItem(3,69,0,0)
				else
							break;
				end;
			end;
		SetFightState(1)
		AddMSPlayer(4,1)
		SetLogoutRV(1)
		SetTask(421,GetMissionV(1))
		local pos = 
		{
			{x=1671,y=3035},
			{x=1525,y=3144},
			{x=1592,y=3387},
			{x=1786,y=3269}
		}
		local sel=random(1,5)
		NewWorld(70,pos[sel].x,pos[sel].y)
		StopUsePills()
		Msg2Player("Tr¹ng th¸i tu luyÖn tù ®éng t¾t!")
		CloseDialog()
	elseif(GetGlobalValue(4)==2)then
	    Talk(1,"no","§ang tiÕn hµnh ®¹i chiÕn, xin h·y quay l¹i sau!")
	elseif(GetMSPlayerCount(4,1)>=50)then
	    Talk(1,"no","§· ®ñ 50 ng­êi, xin h·y quay l¹i sau!")
	else
		Talk(1,"no","V¹n Tiªn trËn (Phong) hiÖn ®· ®ãng cöa, xin h·y quay l¹i sau!")
	end;
end;

