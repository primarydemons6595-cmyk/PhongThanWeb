
TASK_TARGET = 300
TASK_DAY = 301
TASK_TIMES = 302


--·Ò¤¦«e§Ç¥ô°È
TASK_STEP = 908
liandan_open_task =
{
	isShowButton=function(self)
		if (floor(GetTask(TASK_STEP)/2)<getn(self))then
			return 1
		else
			return 0
		end
	end,

	Exec=function(self)
		local task_val = GetTask(TASK_STEP)
		local step = floor(task_val/2)+1
		if (step <= getn(self)) then
			if (mod(task_val,2)==0)then
				self[step]:GenTask()
			else
				self[step]:CheckTask()
			end
		else
			MsgBox("Thµnh c«ng råi! Sau nµy mçi ngµy ®Òu cã thÓ ®Õn lµm nhiÖm vô <color=green>luyÖn tiªn ®¬n<color>.","no")
		end
	end,

	[1]=
	{
		GenTask=function(self)
			TaskNote(TASK_STEP, 1)
			SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
			MsgBox("Tr­íc tiªn ng­¬i gióp ta trõ khö <color=green>Cöu Linh<color>, sau ®ã sÏ bµn chuyÖn luyÖn thuèc.","no")
		end,

		CheckTask=function(self)
			Talk(1,"no","Ng­¬i ch­a tiªu diÖt ®­îc <color=green>Cöu Linh<color> ­?")
		end,
	},
	[2]=
	{
		GenTask=function(self)
			SetTask(TASK_STEP, GetTask(TASK_STEP) + 2)
			TaskNote(TASK_STEP, -1)
			liandan_open()
		end,

		CheckTask=function(self)
			--¤£¥i¯à°õ¦æ¨ì
		end,
	},
	[3]=
	{
		GenTask=function(self)
			SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
			TaskNote(TASK_STEP, 3)
			MsgBox("Ha! ha! <color=green>Cöu Linh<color> diÖt xong råi! B©y giê h·y ®i t×m <color=green>Toµn T©m ®inh<color>, <color=green>L¹c Hån chung<color>, <color=green>Hång Hå L«<color>, <color=green>Ngäc H­ Phï<color>, <color=green>Lam B¶o Th¹ch<color>, <color=green>Hång B¶o Th¹ch<color> mçi thø <color=red>1<color> c¸i vÒ ®©y","no")
		
		end,
		CheckTask=function(self)
			local item_lvl_1 =  GetItemLevel2(0,4,18)
			local item_lvl_2 =  GetItemLevel2(0,4,19)
			local item_lvl_3 =  GetItemLevel2(0,4,20)
			local item_lvl_4 =  GetItemLevel2(0,4,21)
			if(item_lvl_1 ~= 0 and item_lvl_2 ~= 0 and item_lvl_3 ~= 0 and item_lvl_4 ~= 0 and HaveNormalItem(3,79,0,0)~=0 and HaveNormalItem(3,41,0,0)~=0) then
				DelItem2(0,4,18,item_lvl_1)
				DelItem2(0,4,19,item_lvl_2)
				DelItem2(0,4,20,item_lvl_3)
				DelItem2(0,4,21,item_lvl_4)
				DelNormalItem(3,79,0,0)
				DelNormalItem(3,41,0,0)
				SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
				TaskNote(TASK_STEP, -1)
				liandan_open()
			else
				Talk(1,"no","HiÖn ta ®ang cÇn <color=green>Toµn T©m ®inh<color>, <color=green>L¹c Hån chung<color>, <color=green>Hång Hå L«<color>, <color=green>Ngäc H­ Phï<color>, <color=green>Lam B¶o Th¹ch<color>, <color=green>Hång B¶o Th¹ch<color> mçi thø <color=red>1<color> c¸i.")
			end
		end,
	},
	[4]=
	{
		GenTask=function(self)
			TaskNote(TASK_STEP, 4)
			SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
			MsgBox("B©y giê h·y gióp ta xoay <color=green>Cµn Kh«n Lu©n<color>, nhËn tr¹ng th¸i <color=green>B¹ch Hæ Tinh Qu©n<color> hoÆc <color=green>§¹i Hao Tinh Qu©n<color> th× quya vÒ ®©y!","no")	
		end,

		CheckTask=function(self)
			if(HaveIBBuff(12)~=0 or HaveIBBuff(13)~=0) then
				local s = "B¹ch Hæ Tinh Qu©n"
				if(RemoveIBBuff(12) == 0) then
					RemoveIBBuff(13)
					s = "§¹i Hao Tinh Qu©n"
				end
				SetTask(TASK_STEP, GetTask(TASK_STEP) + 1)
				AddOwnExp(250000)
				TaskNote(TASK_STEP, -1)
				Talk(1,"liandan_open","RÊt tèt! B¹n nhËn ®­îc <color=red>25w<color> ®iÓm kinh nghiÖm.")
			else
				Talk(1,"no","B¹n ph¶i xoay <color=green>Cµn Kh«n Lu©n<color> cho ®Õn khi nhËn tr¹ng th¸i <color=green>B¹ch Hæ Tinh Qu©n<color> hoÆc <color=green>§¹i Hao Tinh Qu©n<color> míi ®­îc!  ")
			end
		end,
	},
}

function  main()
	local opers = 
	{
		{"Ph­¬ng ph¸p míi","liandan_open";show=0},
		{"ChÕ luyÖn tiªn ®¬n","renwu2";show=0},
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
		{"Ph¸ bá phßng luyÖn thuèc","renwu1";show=0},
	}
	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[4].show=1;
	end;

	if(GetBuildingState(DialogNpcIdx)~=0)and(IsOwnerCity()==1)then
		if (GetTongContri()>=100 and GetLevel()>=40)then
			if(liandan_open_task:isShowButton() == 1)then
				opers[1].show=1
			else
				opers[2].show=1
			end
		end
	end;

	BuildingOperator("",opers)
end;

function liandan_open()
	liandan_open_task:Exec()
end

task_db=
{
    {10867,80,0,5,{3,6,0,0}},{10868,160,1,10,{3,8,0,0}},
    {10869,240,2,10,{3,9,0,0}},{10870,320,3,10,{3,10,0,0}},
    {10871,400,4,10,{3,11,0,0}},{10872,480,5,10,{3,12,0,0}},
    {10873,560,6,10,{3,13,0,0}},{10874,570,7,1,{0,4,0,-1}},
    {10875,580,8,1,{0,4,1,-1}},{10876,590,9,1,{0,4,2,-1}},
    {10877,600,10,1,{0,4,3,-1}},{10878,610,11,1,{0,4,4,-1}},
    {10879,620,12,1,{0,4,5,-1}},{10880,720,13,5,{3,22,0,0}},
    {10881,820,14,5,{3,23,0,0}},{10882,920,15,5,{3,24,0,0}},
    {10883,1020,16,5,{3,25,0,0}},{10884,1030,17,1,{0,4,6,-1}},
    {10885,1040,18,1,{0,4,7,-1}},{10886,1050,19,1,{0,4,8,-1}},
    {10887,1060,20,1,{0,4,9,-1}},{10888,1065,21,1,{0,4,18,-1}},
    {10889,1070,22,1,{0,4,19,-1}},{10890,1075,23,1,{0,4,20,-1}},
    {10891,1080,24,1,{0,4,21,-1}},{10892,1082,25,1,{0,4,10,-1}},
    {10893,1084,26,1,{0,4,11,-1}},{10894,1086,27,1,{0,4,12,-1}},
    {10895,1088,28,1,{0,4,13,-1}},{10896,1090,29,1,{0,4,22,-1}},
    {10897,1092,30,1,{0,4,23,-1}},{10898,1094,31,1,{0,4,24,-1}},
    {10899,1096,32,1,{0,4,25,-1}},{10900,1098,33,1,{0,4,26,-1}},
    {10901,1100,34,1,{0,4,27,-1}},{10902,1102,35,1,{0,4,28,-1}},
    {10903,1104,36,1,{0,4,29,-1}},{10904,1114,37,1,{4,39,0,0}},
    {10905,1115,38,1,{0,4,14,-1}},{10906,1116,39,1,{0,4,15,-1}},
    {10907,1117,40,1,{0,4,16,-1}},{10908,1118,41,1,{0,4,17,-1}},
}

function   renwu2()
    local	today = floor(SystemTime()/86400)
    --¸ó¤Ñ³B²z
    if (GetTask(TASK_DAY) ~= today) then
    	SetTask(TASK_DAY, today)
    	SetTask(TASK_TIMES, 0)
    	local target = GetTask(TASK_TARGET)
    	SetTask(TASK_TARGET, 0)
    	if(target > 0) then
    		Talk(1,"renwu2","NhiÖm vô nµy cña b¹n ®· hÕt h¹n!")
    		return
    	end
    end
    local	times = GetTask(TASK_TIMES)
    local renwu=GetTask(TASK_TARGET)
    if(renwu>0)then
        wancheng()
    else
    		if(times < 10) then
    			MsgBox(10864,"check","no")--­×§ï¹ï¸Ü
    		elseif(times < 30)then
    			if(mod(times,10)==0) then
    				if(FindAValidIBItem(8,207,5,0)~=0)then
    					MsgBox("B¹n muèn ®æi <color=green>lß luyÖn ®¬n<color> ®Ó nhËn n/v luyÖn ®¬n?","check_2","no")
    				else
    					Talk(1,"no","Muèn tiÕp tôc lµm n/v luyÖn ®¬n b¹n ph¶i cã <color=green>lß luyÖn ®¬n<color>.")
    				end
    			else
    				MsgBox(10864,"check","no")--­×§ï¹ï¸Ü
    			end
    		else
    			Talk(1,"no","H«m nay kh«ng thÓ tiÕp tôc nhiÖm vô luyÖn ®¬n!")
    		end
    end;
end;

function   check()	
    local renwu=GetTask(TASK_TARGET)
    local lvl=GetLevel()
    local max_range=1118
    if(lvl<=50)then
        max_range=1080
    elseif(lvl<=70)then
        max_range=1114
    end    
    if(renwu==0)then
       local sel=random(1,max_range)
       for i=1,getn(task_db) do
            if(sel<=task_db[i][2])then
                Talk(1,"no",task_db[i][1])
                SetTask(TASK_TARGET,i)
                TaskNote(30,task_db[i][3])
                break
            end
       end
    end
end;

function check_2()
	local i = FindAValidIBItem(8,207,5,0)
	if (i ~= 0) then
		CostIBItem(i)
		check()
	else
		Talk(1,"no","Muèn tiÕp tôc lµm n/v luyÖn ®¬n b¹n ph¶i cã <color=green>lß luyÖn ®¬n<color>.")
	end
end


function wancheng()
    local  renwu=GetTask(TASK_TARGET)
    if(renwu>0 and renwu<=getn(task_db))then
        local count=task_db[renwu][4]
        local id=task_db[renwu][5]
        if(id[1]==0)then
            local level=GetItemLevel2(0,id[2],id[3])
            if(level>=1)then
                DelItem2(0,id[2],0,level)
                TaskNote(30,-1)
                SetTask(TASK_TARGET,0)
                jiangli()
            else
                Talk(1,"no",10911)
            end
        elseif(id[1]==3)then
            local num=HaveNormalItem(3,id[2],id[3],id[4])
            if(num>=count)then
                for i=1,count do
                    DelNormalItem(3,id[2],id[3],id[4])
                end
                TaskNote(30,-1)
                SetTask(TASK_TARGET,0)
                jiangli()
            else
                Talk(1,"no",10911)
            end
        elseif(id[1]==4)then
            if(HaveEventItem(id[2])==1)then
                DelEventItem(id[2])
                TaskNote(30,-1)
                SetTask(TASK_TARGET,0)
                jiangli()
            else
                Talk(1,"no",10911)
            end
        end          
    end
end;

function jiangli()
	local exp = 300*GetLevel()
	local times = GetTask(TASK_TIMES) + 1 
	SetTask(TASK_TIMES, times)
	local str = ""
	if (mod(times,10)==0) then
		exp = 1500*GetLevel()
		AddCityIndexRes(2,1)
		AddTongContri(1)
		Msg2TongMember(GetName().."Hoµn thµnh nhiÖm vô luyÖn ®¬n, gç cña Thµnh thÞ + 1 ")
		str = "vµ <color=red>1<color> ®iÓm cèng hiÕn, ®ång thêi gç trong kho l­¬ng Thµnh thÞ t¨ng <color=red>1<color> "
	else
	end
	AddOwnExp(exp)
	Talk(1,"no","B¹n nhËn ®­îc <color=red>"..exp.."<color> ®iÓm kinh nghiÖm"..str..". ")
end

function  renwu1()
		MsgBox(10861,"chai","no")
end;

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end;

function   sm()
		Talk(1,"no",10860)
end;

function  no()
		CloseDialog()
end;
