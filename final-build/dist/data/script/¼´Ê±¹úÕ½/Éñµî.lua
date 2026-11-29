
--mob_list={NAME,TYPE_ID,COUNT}
--item_list={NAME,ITEM_ID,COUNT}

--¶}©lªá¥c¥ô°È¥Î
TASK_STEP=888
TASK_INFO=889
TASK_TARGET=894
--ªá¥c¥ô°È¥Î
TASK_DAY =890 --¤é´Á
TASK_TIMES=891 --¦¸¼Æ


--¶}±Òªá¥c¥ô°Èªº¥ô°È*_@
huahui_open_task=
{
	isShowButton=function(self)
		if (floor(GetTask(TASK_STEP)/2)<getn(self))then
			return 1
		else
			return 0
		end
	end,

	Exec=function(self)
		local step = GetTask(TASK_STEP)
		if (mod(step,2) ~= 0)then
			self:CheckTask(floor(step/2) + 1)
		else
			self:GenTask(floor(step/2) + 1)
		end
	end,

	GenTask=function(self,step)
		if(step <= getn(self))then
			local s = "Tuy ng­¬i ®ång ý gióp ta nh­ng còng ph¶i tr¶i qua thö nghiÖm!"
			local mob_count = getn(self[step].mob_list)
			local target = 0
			if ( mob_count > 0) then
				s = s.."Ng­¬i ph¶i h¹ "
				for i = 1, mob_count do
					s = s.."<color=green>"..self[step].mob_list[i][1].."<color><color=red>"..self[step].mob_list[i][3].."<color>; "
					target = SetByte(target, i, self[step].mob_list[i][2])
				end
			end
			local item_count = getn(self[step].item_list)
			if (item_count > 0) then
				s = s.."Ng­¬i mau gióp ta t×m "
				for i = 1, item_count do
					s = s.."<color=green>"..self[step].item_list[i][1].."<color><color=red>"..self[step].item_list[i][3].."<color> "
				end
			end
			SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
			SetTask(TASK_INFO, 0)
			SetTask(TASK_TARGET, target)
			self[step]:TaskNote()
			MsgBox(s.."Hoµn thµnh xong quay vÒ t×m ta!", "no")
		else
			TaskNote(TASK_TARGET, -1)
			MsgBox("Tèt l¾m! Sau nµy mçi ngµy ng­¬i ®Òu cã thÓ ®Õn nhËn nhiÖm vô <color=green>Hoa thÇn bÝ<color>. ","no")
		end
	end,

	CheckTask=function(self,step)
		local task_info = GetTask(TASK_INFO)
		local pass = 1
		for i = 1, getn(self[step].mob_list) do
			if (GetByte(task_info, i) < self[step].mob_list[i][3])then
				pass = 0
				break
			end
		end
		for i = 1, getn(self[step].item_list) do
			local itemid = self[step].item_list[i][2]
			if (HaveNormalItem(itemid[1], itemid[2], itemid[3], itemid[4])< self[step].item_list[i][3])then
				pass = 0
				break
			end
		end
		if (pass == 1)then
			SetTask(TASK_INFO, 0)
			SetTask(TASK_TARGET, 0)
			SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
			for i = 1, getn(self[step].item_list) do
				local itemid = self[step].item_list[i][2]
				for n = 1, self[step].item_list[i][3] do
					DelNormalItem(itemid[1],itemid[2],itemid[3],itemid[4])
				end
			end
			AddOwnExp(self[step].reward_exp)
			Talk(1,"huahui_open","Qu¶ nhiªn ta kh«ng nh×n lÇm ng­êi. Ng­¬i nhËn ®­îc <color=red>"..self[step].reward_exp.."<color> ®iÓm kinh nghiÖm!")
		else
			local s = "Ng­¬i ch­a hoµn thµnh nhiÖm vô sao l¹i quay l¹i, "
			local mob_count = getn(self[step].mob_list)
			if ( mob_count > 0) then
				s = s.."cßn ph¶i h¹ "
				for i = 1, mob_count do
					local count = self[step].mob_list[i][3] - GetByte(GetTask(TASK_INFO), i)
					if (count > 0) then
						s = s.."<color=green>"..self[step].mob_list[i][1].."<color><color=red>"..(count).."<color>; "
					end
				end
			end
			local item_count = getn(self[step].item_list)
			if (item_count > 0) then
				s = s.."cßn ph¶i mang vÒ "
				for i = 1, item_count do
					s = s.."<color=green>"..self[step].item_list[i][1].."<color><color=red>"..self[step].item_list[i][3].."<color> "
				end
			end
			Talk(1,"no", s.."Mau ®i ®i!")
		end
	end,

	[1]={
		mob_list={{"Ng­u S¸t",13,50},{"Gi¸p Cèt",14,50},{"H¾c Phong",19,50}},
		item_list={},
		reward_exp=20000,
		TaskNote=function()
			TaskNote(TASK_TARGET, 1, 0, 0 ,0)
		end
	},
	[2]={
		mob_list={{"D¹ Xoa",16,50},{"Giang Quy",25,50}},
		item_list={},
		reward_exp=20000,
		TaskNote=function()
			TaskNote(TASK_TARGET, 2, 0, 0)
		end
	},
	[3]={
		mob_list={{"Thiªn H¹o",17,50}},
		item_list={},
		reward_exp=20000,
		TaskNote=function()
			TaskNote(TASK_TARGET, 3, 0)
		end
	},
	[4]={
		mob_list={{"Sa Hån",18,50}},
		item_list={	},
		reward_exp=20000,
		TaskNote=function()
			TaskNote(TASK_TARGET, 4, 0)
		end
	},
	[5]={
		mob_list={},
		item_list={
								{"Háa vò",{3,8,0,0},200},
								{"Ngäc cèt",{3,9,0,0},200},
								{"§o¶n KiÕm",{3,10,0,0},200},
								{"M¶nh Gi¸p",{3,11,0,0},200},
								{"MÆt Quû",{3,12,0,0},200},
								{"B¨ng c¬",{3,13,0,0},200}
							},
		reward_exp=50000,
		TaskNote=function()
			TaskNote(TASK_TARGET, 5)
		end

	}
}

function  main()
	local opers = 
	{
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
		{"Kh¶o nghiÖm","huahui_open";show=0},
		{"Hoa thÇn bÝ","renwu";show=0},
		{"Hái vÞ trÝ","datan";show=0},
		{"Ph¸ §iÖn Phong ThÇn","renwu1";show=0},
	}

	if (IsOwnerCity()==1)then
		if(IsHaveTongRight(11)==1)then
			opers[5].show=1
		end
		if(GetBuildingState(DialogNpcIdx)~=0) then
			if(GetLevel()>=30)then
				if(huahui_open_task:isShowButton() == 1)then
					opers[2].show=1
				else
					opers[3].show=1
				end
				if(GetTask(350)==1)or(GetTask(351)==1)or(GetTask(352)==1)or(GetTask(353)==1)or(GetTask(354)==1)or(GetTask(355)==1)or(GetTask(356)==1)or(GetTask(357)==1)or(GetTask(358)==1)or(GetTask(359)==1)or(GetTask(360)==1)or(GetTask(361)==1)or(GetTask(362)==1)or(GetTask(363)==1)or(GetTask(364)==1)then
					opers[4].show=1
				end
			end
		end
	end

	BuildingOperator("",opers)
end

function huahui_open()
	huahui_open_task:Exec()
end

function  renwu()
	local today = floor(SystemTime()/86400)
	if(GetTask(TASK_DAY) ~= today)then
		SetTask(TASK_DAY, today)
		SetTask(TASK_TIMES, 0)
		for i=350,364 do
			SetTask(i, 0)
		end
	end

	local sum = 0
	for i=350,364 do
		sum = sum + GetTask(i)
	end

	local times = GetTask(TASK_TIMES)
	if(sum == 0)then --¨S»â¥ô°È
		if (times < 5) then -- ¥¿±`¥ô°È
			if (mod(times, 5) == 0) then
				if (GetCash() >= 50000) then
					MsgBox(10969,"check_1","no")
				else
					Talk(1,"no","NhËn nhiÖm vô Hoa thÇn bÝ cÇn <color=green>50000<color> l­îng. ")
				end
			else
				check()
			end
		elseif(times < 20) then --IB´«¨úªº¤T½ü¥ô°È
			if (mod(times, 5) == 0) then
				if(GetCash() >= 50000 and FindAValidIBItem(8,206,5,0) ~= 0)then
					MsgBox("Giao <color=green>Thiªn Tiªn Thñy<color> vµ <color=green>50000<color> l­îng nhËn nhiÖm vô chø?","check_2","no")
				else
					Talk(1,"no","NhËn nhiÖm vô Hoa thÇn bÝ cÇn <color=green>Thiªn Tiªn Thñy<color> vµ <color=green>50000<color> l­îng. ")
				end
			else
				check()
			end
		else
			Talk(1,"no","H«m nay ®· kh«ng thÓ nhËn nhiÖm vô T×m hoa")
		end
	elseif( sum == 1)then -- »â¹L¥ô°È¤F
		MsgBox(10971,"no")
	else -- ¥æ¥ô°È
		local exp = 400*GetLevel()
		AddOwnExp(exp)
		local str = "Hay l¾m! Ng­¬i nhËn ®­îc <color=red>"..exp.."<color> ®iÓm kinh nghiÖm"
		if (mod(times,5) == 0) then --²Ä5¦¸µ¹¸ê·½©M°^Äm«×
			AddCityIndexRes(1,1)
			AddTongContri(1)
			Msg2TongMember(GetName().."Hoµn thµnh 1 lÇn nhiÖm vô t×m Hoa, h­¬ng liÖu Thµnh thÞ +1")
			str = str.."vµ <color=red>1<color> ®iÓm cèng hiÕn, ®ång thêi t¨ng thªm h­¬ng liÖu trong th­¬ng khè <color=red>1<color>"
		end
		Msg2Player("NhËn ®iÓm kinh nghiÖm cña Phong ThÇn ®iÖn")			
		for i = 350,364 do
			SetTask(i, 0)
		end
		TaskNote(34,15)
		MsgBox(str..". ","no") --##
	end
end

map_name={
	"Ngäc H­ cung",
	"Sïng thµnh ®¹i doanh",
	"Xi V­u Mé",
	"TriÒu Ca",
	"T©y Kú",
	"Diªu Tr×",
	"Phong ThÇn ®µi",
	"Kho¸ng tr­êng",
	"Ch©n nói C«n L«n",
	"Sïng thµnh",
	"Du Hån",
	"Tam S¬n ",
	"§ång Quan",
	"M¹nh T©n",
	"TrÇn §­êng",
}

function check()
		SetTask(TASK_TIMES, GetTask(TASK_TIMES) + 1)
		local  i=random(0,14)
		SetTask(350+i, 1)
		MsgBox(11007+i,"no")
		Msg2Player("®Õn "..map_name[i+1].."t×m Cöu Di")
		TaskNote(34,i)
end

function check_1()
	if(GetCash() >= 50000)then
		Pay(50000)
		check()
	else
		Talk(1,"no","NhËn nhiÖm vô Hoa thÇn bÝ cÇn <color=green>50000<color> l­îng. ")
	end
end;

function check_2()
	local i = FindAValidIBItem(8,206,5,0)
	if(GetCash() >= 50000 and i ~= 0)then
		Pay(50000)
		CostIBItem(i)
		check()
	else
		Talk(1,"no","CÇn <color=green>Thiªn Tiªn Thñy<color> vµ <color=green>50000<color> l­îng ®Ó tiÕp tôc lµm nhiÖm vô T×m hoa")
	end
end;

function datan()
	MsgBox(11024,"data","no")
end;

function data()
	if(GetCash()>=10000)then
		Pay(10000)
		for i = 350,364 do
			if (GetTask(i)==1)then
				MsgBox(10675 + i,"no")
			end
		end
	else
		MsgBox(11040,"no")
	end;
end;

function   sm()
		Talk(1,"no",10967)
end

function  renwu1()
		MsgBox(10861,"chai","no")
end;

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end;

function  no()
		CloseDialog()
end;
