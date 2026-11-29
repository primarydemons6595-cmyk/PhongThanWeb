--description:´¬
--author:yichuan
--data:2004-11-20

function main()

	if(GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then
		Msg2Player("Tr¹ng th¸i nµy kh«ng thÓ ngåi thuyÒn.")
	elseif (GetTask(141)==DialogNpcIdx) then
		MsgBox("§ång ı lªn thuyÒn ®Õn Tam Tiªn ®¶o chø?","enter","no")
		npcindex=DialogNpcIdx
		SetTask(142,npcindex) --±£´æÍæ¼Ò¶Ô»°µÄnpcIndex
	elseif(GetSiegeWeaponPlayerCount(DialogNpcIdx)>0)then
		MsgBox("§ång ı lªn thuyÒn ®Õn Tam Tiªn ®¶o chø?","enter","no")
		npcindex=DialogNpcIdx
		SetTask(142,npcindex) --±£´æÍæ¼Ò¶Ô»°µÄnpcIndex
	else
		Talk(1,"no","§îi chñ thuyÒn ®Õn b¹n míi ®­îc lªn thuyÒn")
    end;
end;

function enter()
		if(GetLevel()>=50)then
			local  skill,type = GetCreatureInfo()
			if(type>=0)then
				 SetCreatureType(skill,type)
			end;
			npcindex=GetTask(142)
			PlayerInOrOut(1, npcindex)
			CloseDialog()
			SetTask(142,0)
			SetTask(143,1)------±íÊ¾´ËÈËÔÚ´¬ÉÏ£¨ÔÚ×èµ²Íâ£©
		else
			Talk(1,"no","§¼ng cÊp cña b¹n d­íi 50, kh«ng thÓ ®i thuyÒn!")
		end;
end;

function no()
		CloseDialog()
		SetTask(142,0)
end;
