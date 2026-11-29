--description:´¬·ò
--author: yichuan
--date:2004/11/17

function main(sel)
	tasks = 
	{
		{"Ra kh¬i","renwu1";show=0},
		{"Khai Minh ®¶o","renwu2";show=0},
		{"§«ng Doanh ®¶o","huodong1";show=0}--9.18»î¶¯
	}
	if (IsPlayerInsideWeapon(PlayerIndex)<=0)and(GetLevel()>=50)then          --Éæ¼°?Îñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿?Îñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
		tasks[1].show=1
	end;
	if (GetMorphType()~=364)and(IsPlayerInsideWeapon(PlayerIndex)<=0)then          --Éæ¼°?Îñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿?Îñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
		tasks[2].show=1
	end;
	
	SayTask(11125,tasks)
end;

function  renwu1()
--		MsgBox(11126,"chuhai","no")
		Talk(1,"no","Long v­¬ng d¹o nµy h×nh nh­ th­êng xuyªn næi giËn v« cí! Hay lµ t¹m thêi ch­a nªn ®i vËy!")
end;

function  chuhai()
		if  (GetCash()>=50000)then
					local  carriageindex=NewBoat(65,58944,88640,358)    --¦»¼ÓÒ»Ìõ´¬ÔÚÖ¸¶¨Î»Â÷ÖÜÎ§
					if(carriageindex>0)then
							local  carriagenpcindex = GetSiegeWeaponNpcIndex(carriageindex)
							SetTask(141,carriagenpcindex)
							SetNpcCurCamp(carriagenpcindex,6)
							SetNpcScript(carriagenpcindex, "\\script\\Î´À´\\´¬.lua" )
							Pay(50000)
							CloseDialog()
					else
							Talk(1,"no",11127)
					end;
			else
					Talk(1,"no",11128)
			end;
end;

function renwu2()
	MsgBox("Khai Minh ®¶o ph¶i qua nhiÒu th¸c ghÒnh nguy hiÓm, ta ph¶i thu 5 v¹n. Ng­¬i muèn ®i kh«ng?","yes_1","no")
end

function yes_1()
	if(GetCash()>=50000)then
		Pay(50000)
		SetRevPos(72,226)
		NewWorld(72,1604,3240)
		CloseDialog()
	else
		MsgBox("Ng­¬i kh«ng ®ñ tiÒn th× ph¶i!","no")
	end
end

function no()
		CloseDialog()
end;

