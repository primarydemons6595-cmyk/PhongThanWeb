--¥ô°È´y­zªí®æ¦¡
--{
--	name = ¥ô°È«ö¶s¤Wªº¤å¦r,
--	req_lvl = ª±®a»Ý­n¹F¨ì¤°»ò¯Å§O¤~¥i¥H¬Ý¨ì¥ô°È,
--	stamina_cost= »â¨ú¤@¦¸¥ô°È®ø¯Ó¦h¤Ö¦æ°ÊÂI,
--	reward_exp = §¹¦¨¥ô°È®ÉÀò±o(reward_exp*GetLevel())ªº¸gÅç¼úÀy
--	reward_contribution={1,0} §¹¦¨¥ô°ÈÀò±oªº°^Äm«×¼úÀy «e¤@­Ó¼Æ¦r¬O ¼úÀyªº¼Æ­È¡A«á¤@¼Æ¦r¬O¥ô°È¦¸¼Æ¹F¨ì¹¡©M«á¦A°µ¥ô°È¬O§_¥[°^Äm«× 1¥[¡A0¤£¥[
--	saturability= ¥ô°È¹¡©M¦¸¼Æ¡A¥ô°È²Ö­p§¹¦¨¦¸¼Æ¶W¹L³o­Ó­È¡Aª±®a´N¨C¤Ñ¥u¯à°µ2¦¸³o­Ó¥ô°È¡A¦P®É¼vÅT°^Äm«×ªºÀò±o
--	saturability_task_id= «°¥«²Ö­p¦³¦h¤Ö¤H§¹¦¨³o­Ó¥ô°È
--	target_task_id= °O¿ý¥ô°È¥Ø¼Ð©M¨BÆJªº¥ô°ÈÅÜ¶qID ¨ãÅé¥ô°È¹ï¨ä¼Æ­È§t¸q¸ÑÄÀ¤£¦P
--	count_task_id= ¤µ¤é²Ö­p§¹¦¨¹L¦h¤Ö¦¸³o­Ó¥ô°È
--}

TASK_1 = 852;TASK_2 = 853;TASK_3 = 854;TASK_4 = 855;TASK_5 = 856;TASK_6 = 857;TASK_7 = 858;TASK_8 = 859;
TASK_9 = 860;TASK_10 = 861;TASK_11 = 862;TASK_12 = 863;TASK_13 = 864;TASK_14 = 865;TASK_15 = 866;TASK_16 = 867;
TASK_17 = 868;TASK_18 = 869;TASK_19 = 870;TASK_20 = 871;TASK_21 = 872;TASK_22 = 873;TASK_23 = 874;TASK_24 = 875;
TASK_25 = 876;TASK_26 = 877;TASK_27 = 878;TASK_28 = 879;TASK_29 = 880;TASK_30 = 881;TASK_31 = 882;TASK_32 = 883;
TASK_33 = 884;TASK_34 = 885;TASK_35 = 886

CITY_VAR_1 = 21;CITY_VAR_2 = 22;CITY_VAR_3 = 23;CITY_VAR_4 = 24;CITY_VAR_5 = 25;CITY_VAR_6 = 26;
CITY_VAR_7 = 27;CITY_VAR_8 = 28;CITY_VAR_9 = 29;CITY_VAR_10 = 30;CITY_VAR_11 = 31;CITY_VAR_12 = 32;
CITY_VAR_13 = 33;CITY_VAR_14 = 34;CITY_VAR_15 = 35;CITY_VAR_16 = 36;CITY_VAR_17 = 37;CITY_VAR_18 = 38;

mob_name =
{
"KiÕm Nh©n",
"TuyÕt qu¸i",
"Háa DiÖn",
"X¹ ThÇn",
"B¨ng Lang",
"Lôc Qu¸i",
"Cuång §iªu",
"Hoµn CÈu",
"YÕm Háa",
"Th¶o Tiªn",
"Cæ §iªu",
"Cèt Tinh",
"Ng­u S¸t",
"Gi¸p Cèt",
"ThiÕt Trïng",
"D¹ Xoa",
"Thiªn H¹o",
"Sa Hån",
"H¾c Phong",
"Lôc Quy",
"§ao CÇm",
"Háa Ng­",
"L·o Hå l«",
"L¹c C¬",
"Giang Quy",
"Tr­ Tinh",
"ThiÕt Ng­",
"B¨ng Linh",
"Háa Ma",
"Anh Chiªu ThÇn",
"Cù Th¹ch",
"H¶i S©m",
"Phi Gi¸p",
"Cèt Tinh V­¬ng",
"Ngäc N÷",
"Háa Tµ",
"Hµ Cèt",
"Thanh Hång §¨ng",
"TiÔn §ao thÇn",
"L©n vò s­",
"S¬n D­¬ng yªu",
"L«i Tr¹ch thÇn",
"D· Mao thÇn",
"Th¹ch thÇn",
"Lam Cèt",
"Bè ThÇn",
"Ma N÷",
"Lam Cèt",
"§íi Tr¹i",
"Lôc Ng« ThÇn",
"Phi Thö",
"H­¬ng d©n",
"¶i Nh©n",
"ThiÕt trïng",
"Phi Gi¸p",
"Ngäc N÷",
"D· Mao",
"Lam Cèt",
"Ma N÷",
"§íi Tr¹i",
"Lôc Ng« ThÇn",
}

--¨C¦æ¬O¦P¤@µ¥¯Åªº©Ç
liesha_mob=
{
{1,2,3},
{4,5,6,7},
{8,9,10,11,12},
{13,14,19},
{16,25},
{17},
{18},
{15,20},
{21,22,23},
{24,26,27,28,29},
{30,31,32,33},
{34,35,36,37,38},
{39,40,41},
{42,43},
{44},
{45},
{46},
{47},
{49},
{50},
}

--¦WºÙ,ID
shouji_item=
{
	{"Háa vò",{3,8,0,0}},
	{"Ngäc cèt",{3,9,0,0}},
	{"§o¶n KiÕm",{3,10,0,0}},
	{"M¶nh Gi¸p",{3,11,0,0}},
	{"MÆt Quû",{3,12,0,0}},
	{"B¨ng c¬",{3,13,0,0}},
	{"§Þa t©m",{3,22,0,0}},
	{"Phong \178\92",{3,23,0,0}},
	{"Thñy hån",{3,24,0,0}},
	{"Háa linh",{3,25,0,0}},
	{"§Çu Lam B¸",{4,166,0,1}},
	{"§Çu ThiÕt Bè",{4,167,0,1}},
	{"§Çu Kim Tr¹i",{4,168,0,1}},
	{"§Çu C«n Bèi",{4,169,0,1}},
	{"§Çu §¹i §iªu",{4,170,0,1}},
	{"§Çu NhÞ Lang ThÇn",{4,171,0,1}},
	{"§Çu Bµn Cæ",{4,172,0,1}},
	{"§Çu Giao long",{4,173,0,1}}
}

songxin_map=
{
	"Sïng thµnh ®¹i doanh",
	"Ngäc H­ cung",
	"Xi V­u Mé",
	"TriÒu Ca",
	"T©y Kú",
	"Diªu Tr×",
	"Phong ThÇn ®µi"
}

songxin_kind=
{
"§¹i phu",
"T¹p hãa Th­¬ng",
"Vâ s­",
"Thî ®ång"
}

--¦WºÙ,ID,¼Æ¶q
songxin_item=
{
	{"TiÓu Hång ®¬n",{1,0,0,1},100},
	{"Trung Hång ®¬n",{1,1,0,1},20},
	{"TiÓu Hoµn ®¬n",{1,3,0,1},100},
	{"Trung Hoµn ®¬n",{1,4,0,1},20},
	{"HuyÒn Vò Gi¸p",{0,2,0,1},1},
	{"Cù §Êu Gi¸p",{0,2,0,2},1},
	{"§Êu TrËn Gi¸p",{0,2,0,3},1},
	{"Vò Khóc Gi¸p",{0,2,0,4},1},
	{"L©m Binh Gi¸p",{0,2,0,5},1},
	{"Tinh Cang Gi¸p",{0,2,0,6},1},
	{"Kú L©n Gi¸p",{0,2,0,7},1},
	{"Thiªn QuyÒn §¹o Bµo",{0,2,1,1},1},
	{"V©n Trung §¹o Bµo",{0,2,1,2},1},
	{"Qu¶ng Thµnh §¹o Bµo",{0,2,1,3},1},
	{"XÝch Tïng §¹o Bµo",{0,2,1,4},1},
	{"Cöu Cung §¹o Bµo",{0,2,1,5},1},
	{"Th¸i Êt §¹o Bµo",{0,2,1,6},1},
	{"ChuÈn §Ò §¹o Bµo",{0,2,1,7},1},
	{"Lang Nha Hé Gi¸p",{0,2,2,1},1},
	{"KhuyÓn V¨n Hé Gi¸p",{0,2,2,2},1},
	{"Tham Lang Hé Gi¸p",{0,2,2,3},1},
	{"B¸o ThÇn Hé Gi¸p",{0,2,2,4},1},
	{"Hæ §Çu Hé Gi¸p",{0,2,2,5},1},
	{"Gi¸c Thó Hé Gi¸p",{0,2,2,6},1},
	{"Kim Ng­u Hé Gi¸p",{0,2,2,7},1},
	{"H¹n §Þa L«i",{7,8,11,0},1},
	{"§iÖn Quang Tr¶m",{7,28,31,0},1},
	{"Bæ T©m Chó",{7,42,45,0},1},
	{"§«ng B¾c Hæ",{0,10,0,8},1},
	{"Phi Gi¸c hæ",{0,10,0,9},1},
	{"XÝch DiÖm Hæ",{0,10,0,10},1},
	{"§¹i bµng ",{0,10,1,8},1},
	{"§­¬ng Hç §iÓu",{0,10,1,9},1},
	{"Thùc Háa §iÓu ",{0,10,1,10},1},
	{"Xuyªn V©n hå ®iÖp",{0,10,2,8},1},
	{"L¨ng V©n hå ®iÖp",{0,10,2,9},1},
	{"Kh«ng Linh Hå ®iÖp",{0,10,2,10},1},
}


--«ö·Ó¥ô°È»Ý¨D³]©w,Åã¥Ü¾Þ§@«ö¶s(«°¥«µ¥¯Å,¨¤¦âµ¥¯Å)
status_name={"(Ch­a nhËn)","(Hoµn thµnh)","(§· nhËn)"}
function show_buttons(tasks, callback)
	local opers ={}
	local _,_,_,_,city_lvl=GetCityInfo()
	city_lvl = city_lvl + 1
	local player_lvl=GetLevel()
	local count = 0
	local info = ""
	for i =1,getn(tasks) do
		local val = tasks[i]
		if (player_lvl >= val.req_lvl and city_lvl>=1) then
			opers[i]= val.name..val.desc..status_name[tasks.get_status(val)].."/"..callback..i
			count = count + 1
			 for n = 1,getn(val.building) do
			 	info = info..val.name.."§¹t (<color=green>"..GetCityTask(val.saturability_task_id).."/"..val.building[n][2].."<color>) lÇn kiÕn t¹o"..val.building[n][1].."\n"
			 end
		end
		city_lvl = city_lvl - 1
	end
	Say(info, count, opers)
end


--ÀË¬d¥ô°È­­¨î±ø¥ó, °õ¦æ±µ¥ô°È©Î¥æ¥ô°È¾Þ§@
function normal_process(tasks, idx)
	local task = tasks[idx]
	if(GetTask(task.target_task_id)==0)then
		if (get_all_task_count() < 50) then -- ¨C¤Ñ³Ì¦h°µ50¦¸
			if(get_stamina() >= task.stamina_cost ) then
				if(GetCityTask(task.saturability_task_id) > task.saturability)then
					if(GetTask(task.count_task_id)< 2)then
						tasks.gen_task(task, 0)
					else
						Talk(1,"no","<color=green>"..task.name.."<color> mçi ngµy nhËn tèi ®a <color=green>2<color> lÇn")
					end
				else
					tasks.gen_task(task, 0)
				end
			else
				Talk(1,"no","§iÓm hµnh ®éng kh«ng ®ñ! Cã thÓ dïng thö <color=green>Hµnh qu©n lÖnh<color>")
			end
		else
			Talk(1,"no","Mçi ngµy nhËn tèi ®a <color=green>50<color> lÇn nhiÖm vô lÝnh ®¸nh thuª")
		end
	else
		tasks.check_task(task)
	end
end

--§¹¦¨¥ô°È¡A¼W¥[­p¼Æ¡A¦©¦æ°ÊÂI¡Aµ¹¼úÀy (½Õ¥ÎªÌ­t³d±ø¥óÀË¬d)
function task_clear(task)
	TaskNote(task.target_task_id, -1)
	SetTask(task.target_task_id, 0)
	local city_task_saturability = GetCityTask(task.saturability_task_id)
	SetCityTask(task.saturability_task_id, city_task_saturability+1)
	local str = "B¹n ®· hoµn thµnh n/v <color=green>"..task.name.."<color> nhËn ®­îc <color>"..(GetLevel()* task.reward_exp).."<color> ®iÓm kinh nghiÖm"
	AddOwnExp(GetLevel()* task.reward_exp)
	if((task.reward_contribution[2] == 1) or (city_task_saturability <= task.saturability))then
		AddTongContri(task.reward_contribution[1])
		str = str.."vµ <color=green>"..task.reward_contribution[1].."®iÓm cèng hiÕn"
	end
	Msg2TongMember(GetName().."Hoµn thµnh nhiÖm vô "..task.name)
	Talk(1,"no",str..", n¨ng lùc x©y dùng l·nh ®Þa cña b¹n ®· t¨ng lªn.")
end

--¥ô°È¼Æ¾Ú
task_db=
{
	--Ây±þ¥ô°È
	liesha=
	{
		[1]={
			idx = 1,
			name = "N/v s¸t thñ cÊp 1",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=20,
			stamina_cost=1,
			reward_exp=500, -- AddOwnExp(reward_exp*GetLevel())
			reward_contribution={1,0}, --{¼úÀyÂI¼Æ,¬O§_­«½ÆÀò±o}
			saturability=1000,	-- ¶W¹L(>=)³o­Ó¦¸¼Æ«á,¨C¤Ñ¨C¤H¥u¯à°µ¤@¦¸
			target_task_id=TASK_1,
			count_task_id=TASK_2,
			saturability_task_id=CITY_VAR_1,
			callback="renwu_liesha_1_accept",
			target =
			{
				range={1,6},
				count=50,
			},
			building = 
			{
				{"§iÖn Lu©n håi",1000},
				{"TiÔn th¸p",5000}
			}
		},
		[2]={
			idx = 2,
			name = "N/v s¸t thñ cÊp 2",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=40,
			stamina_cost=1,
			reward_exp=800,
			reward_contribution={1,0},
			target_task_id=TASK_3,
			count_task_id=TASK_4,
			saturability=1000,
			saturability_task_id=CITY_VAR_2,
			callback="renwu_liesha_2_accept",
			target =
			{
				range={7,10},
				count=50,
			},
			building = 
			{
				{"S©n luyÖn thó",2000}
			}
		},
		[3]={
			idx = 3,
			name = "N/v s¸t thñ cÊp 3",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=60,
			stamina_cost=1,
			reward_exp=1000,
			reward_contribution={1,0},
			target_task_id=TASK_5,
			count_task_id=TASK_6,
			saturability=2500,
			saturability_task_id=CITY_VAR_3,
			callback="renwu_liesha_3_accept",
			target =
			{
				range={11,14},
				count=50,
			},
			building = 
			{
				{"Thao tr­êng",4000}
			}
		},
		[4]={
			idx = 4,
			name = "N/v s¸t thñ cÊp 4",
			desc = "(§iÓm hµnh ®éng 2)",
			req_lvl=70,
			stamina_cost=2,
			reward_exp=1500,
			reward_contribution={1,0},
			target_task_id=TASK_7,
			count_task_id=TASK_8,
			saturability=5000,
			saturability_task_id=CITY_VAR_4,
			callback="renwu_liesha_4_accept",
			target =
			{
				range={15,20},
				count=50,
			},
			building = 
			{
				{"Hý viÖn",8000},
				{"Phßng nghiÒn",20000}
			}
		},
		gen_task=function(task, param)
			randomseed(GetCityTask(CITY_VAR_18) + task.idx)
			local rnd = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
			local r_min = task.target.range[1]
			local r_max = task.target.range[2]
			local line1 = random(r_min, r_max)
			local type1 = liesha_mob[rnd[line1]][random(1,getn(liesha_mob[rnd[line1]]))]
			rnd[line1] = rnd[r_max]
			local line2 = random(r_min, r_max - 1)
			local type2 = liesha_mob[rnd[line2]][random(1,getn(liesha_mob[rnd[line2]]))]
			local count = task.target.count 
			if (param == 1) then
				cost_stamina(task.stamina_cost)
				SetTask(task.count_task_id, GetTask(task.count_task_id) + 1)
				SetTask(task.target_task_id, SetByte(SetByte(SetByte(SetByte(0,1,type1),2,count),3,type2),4,count))
				TaskNote(task.target_task_id,0,mob_name[type1],0,mob_name[type2],0)
				CloseDialog()
			else
				MsgBox("<color=green>"..(task.name).."<color> h«m nay, môc tiªu lµ <color=green>"..mob_name[type1].."<color><color=red>"..count.."<color>, <color=green>"..mob_name[type2].."<color><color=red>"..count.."<color>" ,task.callback,"no")
			end
		end,
	
		get_status=function(task)
			local task_val = GetTask(task.target_task_id)
			if(task_val == 0)then
				return 1
			else
				local count1=	GetByte(task_val,2)
				local count2= GetByte(task_val,4)
				if(count1==0 and count2==0)then
					return 2				
				else
					return 3
				end
			end
		end,
	
		check_task=function(task)
			local task_val = GetTask(task.target_task_id)
			local type1 = GetByte(task_val,1)
			local count1=	GetByte(task_val,2)
			local type2 = GetByte(task_val,3)
			local count2= GetByte(task_val,4)
			if(count1==0 and count2==0)then
				task_clear(task)
			else
				TaskNote(task.target_task_id,-1)
				TaskNote(task.target_task_id,0,mob_name[type1],count1,mob_name[type2],count2)
				Talk(1,"no","Ph¶i hoµn thµnh <color=green>"..(task.name).."<color>, cßn ph¶i h¹ <color=green>"..mob_name[type1].."<color><color=red>"..count1.."<color>, <color=green>"..mob_name[type2].."<color><color=red>"..count2.."<color>" )
			end
		end,
	},
	--¦¬¶°¥ô°È
	shouji=
	{
		[1]={
			idx = 1,
			name = "N/v thu thËp cÊp 1",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=20,
			stamina_cost=1,
			reward_exp=500,
			reward_contribution={1,0},
			target_task_id=TASK_9,
			count_task_id=TASK_10,
			saturability=1000,	
			saturability_task_id=CITY_VAR_5,
			callback="renwu_shouji_1_accept",
			target =
			{
				item_type=2,
				range={1,6},
				count=50,
			},
			building = 
			{
				{"§iÖn Phong thÇn",1000}
			}
		},
		[2]={
			idx = 2,
			name = "N/v thu thËp cÊp 2",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=40,
			stamina_cost=1,
			reward_exp=800,
			reward_contribution={1,0},
			target_task_id=TASK_11,
			count_task_id=TASK_12,
			saturability=1500,
			saturability_task_id=CITY_VAR_6,				
			callback="renwu_shouji_2_accept",
			target =
			{
				item_type=2,
				range={7,10},
				count=50,
			},
			building = 
			{
				{"Phßng luyÖn thuèc",2000},
				{"Hoa ®µn",10000}
			}
		},
		[3]={
			idx = 3,
			name = "N/v thu thËp cÊp 3",
			desc = "(§iÓm hµnh ®éng 2)",
			req_lvl=60,
			stamina_cost=2,
			reward_exp=3000,
			reward_contribution={1,1},
			target_task_id=TASK_13,
			count_task_id=TASK_14,
			saturability=1000,	
			saturability_task_id=CITY_VAR_7,
			callback="renwu_shouji_3_accept",
			target =
			{
				item_type=1,
				range={11,14},
				count=1,
			},
			building = 
			{
				{"§µi Trïng sinh",1000},
				{"T­íng ®µi",4000}
			}
		},
		[4]={
			idx = 4,
			name = "N/v thu thËp cÊp 4",
			desc = "(§iÓm hµnh ®éng 2)",
			req_lvl=70,
			stamina_cost=2,
			reward_exp=4500,
			reward_contribution={1,1},
			target_task_id=TASK_15,
			count_task_id=TASK_16,
			saturability=1000,	
			saturability_task_id=CITY_VAR_8,
			callback="renwu_shouji_4_accept",
			target =
			{
				item_type=1,
				range={15,18},
				count=1,
			},
			building = 
			{
				{"Phßng chiÕn xa",1000}
			}
		},
		gen_task=function(task, param)
			randomseed(GetCityTask(CITY_VAR_18) + task.idx)
			local rnd = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
			local r_min = task.target.range[1]
			local r_max = task.target.range[2]
			local sel = random(r_min, r_max)
			local type1 = rnd[sel]
			local str = "<color=green>"..(task.name).."<color> ®i thu thËp <color=green>"..shouji_item[type1][1]
			local type2 = 0
			if (task.target.item_type ~= 1) then
				rnd[sel] = rnd[r_max]
				type2= rnd[random(r_min, r_max - 1)]
				str = str.."<color>, <color=green>"..shouji_item[type2][1].."<color> mçi thø "
			end
			local count = task.target.count
			if (param == 1) then
				cost_stamina(task.stamina_cost)
				SetTask(task.count_task_id, GetTask(task.count_task_id) + 1)
				SetTask(task.target_task_id, SetByte(SetByte(SetByte(SetByte(0,1,type1),2,count),3,type2),4,count))
				if (task.target.item_type ~= 1) then
					TaskNote(task.target_task_id,0,shouji_item[type1][1],shouji_item[type2][1])
				else
					TaskNote(task.target_task_id,0,shouji_item[type1][1])
				end
				CloseDialog()
			else
				MsgBox(str.."<color=red>"..count.."<color> m¶nh." ,task.callback,"no")
			end
		end,

		get_status=function(task)
			local task_val = GetTask(task.target_task_id)
			if(task_val == 0)then
				return 1
			else
				local type1 = GetByte(task_val,1)
				local type2 = GetByte(task_val,3)
				local item1 = shouji_item[type1][2]
				local item2 = nil
				if (task.target.item_type ~= 1)then
					item2 = shouji_item[type2][2]		
				end
				 
				local count = task.target.count
				if (HaveNormalItem(item1[1],item1[2],item1[3],item1[4]) >= count) and
				 ((task.target.item_type == 1) or (HaveNormalItem(item2[1],item2[2],item2[3],item2[4]) >= count))then
				 	return 2
				else
					return 3
				end
			end
		end,
			
		check_task=function(task)
			local task_val = GetTask(task.target_task_id)
			local type1 = GetByte(task_val,1)
			local type2 = GetByte(task_val,3)
			local item1 = shouji_item[type1][2]
			local item2 = nil
			if (task.target.item_type ~= 1)then
				item2 = shouji_item[type2][2]		
			end
			 
			local count = task.target.count
			if (HaveNormalItem(item1[1],item1[2],item1[3],item1[4]) >= count) and
			 ((task.target.item_type == 1) or (HaveNormalItem(item2[1],item2[2],item2[3],item2[4]) >= count))then
				for i=1,count do
					DelNormalItem(item1[1],item1[2],item1[3],item1[4])
					if (task.target.item_type ~= 1)then
						DelNormalItem(item2[1],item2[2],item2[3],item2[4])
					end
				end
				task_clear(task)
			else
				TaskNote(task.target_task_id,-1)
				if (task.target.item_type ~= 1) then
					TaskNote(task.target_task_id,0,shouji_item[type1][1],shouji_item[type2][1])
				else
					TaskNote(task.target_task_id,0,shouji_item[type1][1])
				end
				local str =  "Ph¶i lµm xong b­íc <color=green>"..(task.name).."<color> ph¶i thu thËp thªm <color=green>"..shouji_item[type1][1]
				if (task.target.item_type ~= 1)then
					str = str.."<color>, <color=green>"..shouji_item[type2][1].."<color> mçi thø "
				end
				Talk(1,"no",str.."<color=red>"..count.."<color> m¶nh.")			
			end
		end,
	},
	--°e«H¥ô°È ¦r¸`¤À§G1:°e«H¥Ø¼Ð¤@2:°e«H¥Ø¼Ð¤G3:°e«H§¹¦¨±¡ªp4:»Ý¨Dª««~
	songxin=
	{
		[1]={
			idx = 1,
			name = "N/v ®­a th­ cÊp 1",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=20,
			stamina_cost=1,
			reward_exp=500,
			reward_contribution={1,0},
			target_task_id=TASK_17,
			count_task_id=TASK_18,
			saturability=1000,	
			saturability_task_id=CITY_VAR_9,
			callback="renwu_songxin_1_accept",
			target=
			{
				kind=1,
				range={1,7},
				item_range={1,4},
			},
			building = 
			{
				{"D­îc ®iÕm",1000}
			}
		},
		[2]={
			idx = 2,
			name = "N/v ®­a th­ cÊp 2",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=20,
			stamina_cost=1,
			reward_exp=800,
			reward_contribution={1,0},
			target_task_id=TASK_19,
			count_task_id=TASK_20,
			saturability=1500,	
			saturability_task_id=CITY_VAR_10,
			callback="renwu_songxin_2_accept",
			target=
			{
				kind=2,
				range={1,7},
				item_range={5,25},
			},
			building = 
			{
				{"Cæ L©u",2000}
			}
		},
		[3]={
			idx = 3,		
			name = "N/v ®­a th­ cÊp 3",
			desc = "(§iÓm hµnh ®éng 1)",
			req_lvl=40,
			stamina_cost=1,
			reward_exp=1000,
			reward_contribution={1,0},
			target_task_id=TASK_21,
			count_task_id=TASK_22,
			saturability=2500,	
			saturability_task_id=CITY_VAR_11,
			callback="renwu_songxin_3_accept",
			target=
			{
				kind=3,
				range={1,7},
				item_range={26,28},
			},
			building = 
			{
				{"Phßng ®¹o cô",4000}
			}
		},
		[4]={
			idx = 4,
			name = "N/v ®­a th­ cÊp 4",
			desc = "(§iÓm hµnh ®éng 2)",
			req_lvl=40,
			stamina_cost=2,
			reward_exp=1500,
			reward_contribution={1,1},
			target_task_id=TASK_23,
			count_task_id=TASK_24,
			saturability=2500,	
			saturability_task_id=CITY_VAR_12,
			callback="renwu_songxin_4_accept",
			target=
			{
				kind=4,
				range={1,6},
				item_range={29,37},
			},
			building = 
			{
				{"HuyÒn ®µn",8000}
			}
		},
		gen_task=function(task, param)
			randomseed(GetCityTask(CITY_VAR_18) + task.idx)
			local rnd = {1,2,3,4,5,6,7}
			local r_min = task.target.range[1]
			local r_max = task.target.range[2]
			local sel = random(r_min, r_max)
			local type1 = rnd[sel]
			rnd[sel] = rnd[r_max]
			local type2 = rnd[random(r_min, r_max - 1)]
			local type3 = random(task.target.item_range[1], task.target.item_range[2])
			if (param == 1) then
				cost_stamina(task.stamina_cost)
				SetTask(task.count_task_id, GetTask(task.count_task_id) + 1)
				SetTask(task.target_task_id, SetByte(SetByte(SetByte(SetByte(0,1,type1),2,type2),3,task.target.kind),4,type3))
				TaskNote(task.target_task_id,0,songxin_map[type1],songxin_map[type2],songxin_item[type3][1],songxin_item[type3][3])
				CloseDialog()
			else
				MsgBox("<color=green>"..(task.name).."<color> môc tiªu h«m t×m cho <color=green>"..songxin_map[type1].."<color> vµ <color=green>"..songxin_map[type2].."<color>  <color=green>"..songxin_kind[task.target.kind].."<color> ®­a tin cho l·nh chóa vµ mang vÒ <color=green>"..songxin_item[type3][1].."<color><color=red>"..songxin_item[type3][3].."<color> m¶nh.",task.callback,"no")
			end
		end,
	
		get_status=function(task)
			local task_val = GetTask(task.target_task_id)
			if(task_val == 0)then
				return 1
			else
				local finish = GetByte(task_val,3)
				local type3 = GetByte(task_val,4)
				local item = songxin_item[type3]
				if ((GetBit(finish,7) ~= 0) and (GetBit(finish,8) ~= 0) and (HaveNormalItem(item[2][1],item[2][2],item[2][3],item[2][4]) >= item[3])) then
					return 2
				else
					return 3
				end
			end
		end,	
	
		check_task=function(task)
			local task_val = GetTask(task.target_task_id)
			local type1 = GetByte(task_val,1)
			local type2 = GetByte(task_val,2)
			local finish = GetByte(task_val,3)
			local type3 = GetByte(task_val,4)
			local item = songxin_item[type3]
			if ((GetBit(finish,7) ~= 0) and (GetBit(finish,8) ~= 0) and (HaveNormalItem(item[2][1],item[2][2],item[2][3],item[2][4]) >= item[3])) then
				for i=1,item[3] do
					DelNormalItem(item[2][1],item[2][2],item[2][3],item[2][4])
				end
				task_clear(task)
			else
				TaskNote(task.target_task_id,-1)
				TaskNote(task.target_task_id,0,songxin_map[type1],songxin_map[type2],item[1],item[3])
				Talk(1,"no","Ph¶i lµm xong b­íc <color=green>"..(task.name).."<color> cÇn ®­a <color=green>"..songxin_map[type1].."<color> vµ <color=green>"..songxin_map[type2].."<color>  <color=green>"..songxin_kind[task.target.kind].."<color> tin tøc vµ mang vÒ <color=green>"..item[1].."<color><color=red>"..item[3].."<color> m¶nh.")
			end
		end,	
	},
	--PVP ¥ô°È
	pvp=
	{
		[1]={},[2]={},[3]={}, --¦û¦ì
		[4]={
			idx = 4,
			name = "NhiÖm vô PK",
			desc = "(§iÓm hµnh ®éng 2)",
			req_lvl=0,
			stamina_cost=2,
			reward_exp=3000,
			reward_contribution={1,1},
			target_task_id=TASK_31,
			count_task_id=TASK_32,
			saturability=1000,
			saturability_task_id=CITY_VAR_16,
			callback="renwu_pvp_4_accept",
			target=
			{
			},
			building = 
			{
				{"TÕ ®µn",8000},
				{"C©y",10000}
			}
		},
		gen_task=function(table)
			randomseed(GetCityTask(CITY_VAR_18) + task.idx)
	
		end,
		get_status=function(task)
			return 1
		end,
		check_task=function(table)

		end,
		info = "",
	},
}

function main()
	local opers = 
	{
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
		{"N/v lÝnh ®¸nh thuª","renwu";show=0},
		{"Ph¸ bá tr¹i lÝnh ®¸nh thuª","renwu1";show=0},
	}

	if (IsOwnerCity()==1) then
		if(IsHaveTongRight(11)==1)then
				opers[3].show=1
		end
		if(GetBuildingState(DialogNpcIdx)~=0)then
			opers[2].show=1
		end
	end
	BuildingOperator("",opers)
end

--¦pªG¸ó¤Ñ¡A«°¥«¥ô°ÈÃþ«¬­«¸m
function city_var_reset(today)
	if(GetCityTask(CITY_VAR_17)~= today) then
		SetCityTask(CITY_VAR_17, today)
		SetCityTask(CITY_VAR_18, random(2147483647))
	end
end

--¦pªG¸ó¤Ñ,©Ò¦³¥ô°È¦Û°Ê¨ú®ø
function player_task_reset()
	local showmsg = 0
	local today = GetCityTask(CITY_VAR_17)
	if (today ~= GetTask(TASK_35)) then
		SetTask(TASK_35, today)
		reset_stamina()
		for _,t in task_db do
			for i = 1,getn(t) do
				local val = t[i]
				if (val.name ~= nil)then
					if (GetTask(val.target_task_id) ~= 0)then
						showmsg = 1
					end
					SetTask(val.target_task_id, 0)
					SetTask(val.count_task_id, 0)
				end
			end
		end
		if(showmsg == 1)then
			Msg2Player("NhiÖm vô Thµnh thÞ xÊp xÕp l¹i. Tù ®éng hñy tÊt c¶ nhiÖm vô lÝnh ®¸nh thuª.")
			TopMessage("NhiÖm vô Thµnh thÞ xÊp xÕp l¹i, tù ®éng hñy nhiÖm vô tr­íc ®ã")
		end
	end
end

--¤µ¤Ñ¤w¸g§¹¦¨ªº©Ò¦³¥ô°ÈªºÁ`¼Æ
function get_all_task_count()
		local ret = 0
		for _,t in task_db do
			for i=1,getn(t) do
				local val = t[i]
				if (val.name ~= nil)then
					ret = ret + GetTask(val.count_task_id)
				end
			end
		end
		return ret
end

--¨ú±o¦æ°ÊÂI¼Æ
function get_stamina()
	return GetTask(TASK_33) + GetTask(TASK_34)
end
--¨C¤é«ì´_¦æ°ÊÂI
function reset_stamina()
	SetTask(TASK_33, 5)
end
--¦©¦æ°ÊÂI¼Æ
function cost_stamina(val)
	for i = 1,val do
		local stamina = GetTask(TASK_33)
		if(stamina > 0)then
			SetTask(TASK_33, stamina - 1)
		else
			local stamina_ib = GetTask(TASK_34)
			if(stamina_ib > 0)then
				SetTask(TASK_34, stamina_ib - 1)
			end
		end
	end
end

function	renwu()
	local opers =
	{
		{"Truy s¸t ","renwu_liesha";show=1},
		{"Thu thËp","renwu_shouji";show=1},
		{"§­a tin","renwu_songxin";show=1},
		{task_db["pvp"][4].name,"renwu_pvp";show=0},
	}
	-- ¹Á¸Õ­«¸m«°¥«¥ô°È
	city_var_reset(floor(SystemTime()/86400))
	-- ¹Á¸Õ­«¸m­Ó¤H¥ô°È
	player_task_reset()

	-- PVP¥ô°Èªº¯S®í³B²z
	local _,_,_,_,lvl=GetCityInfo()
	lvl = lvl + 1
	if(lvl>=4) then
		opers[4].show=0
	end
	SayTask("NhËn nhiÖm vô lÝnh ®¸nh thuª cÇn <color=green>®iÓm hµnh ®éng<color> nhÊt ®Þnh, hiÖn b¹n cã <color=green>"..get_stamina().."<color> ®iÓm, mçi ngµy b¹n tù ®éng bæ sung 5 ®iÓm hµnh ®éng. Khi l·nh ®Þa thèng kª nhiÖm vô lÝnh ®¸nh thuª ®¹t mét møc nµo ®ã sÏ nhËn ®­îc quyÒn lîi x©y dùng kiÕn tróc ®Æc biÖt. Ng­êi ch¬i cã thÓ lµm nhiÒu nhiÖm vô ®Ó ®¹t ®ñ sè l­îng. NhiÖm vô cïng lo¹i mçi ngµy lµm nhiÒu nhÊt lµ 2 lÇn.",opers)
end

--¬°¤F©M¹CÀ¸¦^½Õ¾÷¨î°µ±µ¤f¦Ó³Ð¥ßªº¬ÛÀ³¨ç¼Æ
function renwu_pvp()
	renwu_pvp_4()
end

function renwu_pvp_4()
	normal_process(task_db["pvp"], 4)
end

function renwu_pvp_4_accept()
	task_db["pvp"].gen_task(task_db["pvp"][4], 1)
end


function renwu_liesha()
	show_buttons(task_db["liesha"],"renwu_liesha_")
end
function renwu_liesha_1()
	normal_process(task_db["liesha"], 1)
end
function renwu_liesha_2()
	normal_process(task_db["liesha"], 2)
end
function renwu_liesha_3()
	normal_process(task_db["liesha"], 3)
end
function renwu_liesha_4()
	normal_process(task_db["liesha"], 4)
end

function renwu_liesha_1_accept()
	task_db["liesha"].gen_task(task_db["liesha"][1], 1)
end
function renwu_liesha_2_accept()
	task_db["liesha"].gen_task(task_db["liesha"][2], 1)
end
function renwu_liesha_3_accept()
	task_db["liesha"].gen_task(task_db["liesha"][3], 1)
end
function renwu_liesha_4_accept()
	task_db["liesha"].gen_task(task_db["liesha"][4], 1)
end


function renwu_shouji()
	show_buttons(task_db["shouji"],"renwu_shouji_")
end

function renwu_shouji_1()
	normal_process(task_db["shouji"], 1)
end
function renwu_shouji_2()
	normal_process(task_db["shouji"], 2)
end
function renwu_shouji_3()
	normal_process(task_db["shouji"], 3)
end
function renwu_shouji_4()
	normal_process(task_db["shouji"], 4)
end
function renwu_shouji_1_accept()
	task_db["shouji"].gen_task(task_db["shouji"][1], 1)
end
function renwu_shouji_2_accept()
	task_db["shouji"].gen_task(task_db["shouji"][2], 1)
end
function renwu_shouji_3_accept()
	task_db["shouji"].gen_task(task_db["shouji"][3], 1)
end
function renwu_shouji_4_accept()
	task_db["shouji"].gen_task(task_db["shouji"][4], 1)
end


function renwu_songxin()
	show_buttons(task_db["songxin"],"renwu_songxin_")
end

function renwu_songxin_1()
	normal_process(task_db["songxin"], 1)
end
function renwu_songxin_2()
	normal_process(task_db["songxin"], 2)
end
function renwu_songxin_3()
	normal_process(task_db["songxin"], 3)
end
function renwu_songxin_4()
	normal_process(task_db["songxin"], 4)
end
function renwu_songxin_1_accept()
	task_db["songxin"].gen_task(task_db["songxin"][1], 1)
end
function renwu_songxin_2_accept()
	task_db["songxin"].gen_task(task_db["songxin"][2], 1)
end
function renwu_songxin_3_accept()
	task_db["songxin"].gen_task(task_db["songxin"][3], 1)
end
function renwu_songxin_4_accept()
	task_db["songxin"].gen_task(task_db["songxin"][4], 1)
end
--------------------------------------------------------------------------------------
function   sm()
		Talk(1,"no",11053)
end

function  renwu1()
		MsgBox(10861,"chai","no")
end

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end

function  no()
		CloseDialog()
end