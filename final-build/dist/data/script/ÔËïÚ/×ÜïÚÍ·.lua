--description:ïÚÊ¦ ----- ÔËïÚ½»ÈÎÎñNPC£¨ò¿ÓÈÄ¹£©
--author:ÈÙ½¯·É
--data:2004.7.27

function main()
    local playername,guardindex
	playername=GetName()
	guardindex=GetTGuardIndexByPlayerName(playername)
	if (guardindex==0) then
	     Talk(1,"no",11402)
	else
         local  bounty,a,b,c,carriageindex=GetTGuardInfo(guardindex)
		 local  timeparam=GetTGuardTimeScale()/100
		 local  getcredit=10
		 -- ÅĞ¶ÏÊÇ·ñÔÚïÚ³µÀï
		 local insideindex=IsPlayerInsideWeapon(PlayerIndex)
		 if (insideindex==carriageindex) and (carriageindex ~= 0) then
			Talk(1,"no",11403)
			Earn(bounty)
			Msg2Player("B¹n nhËn ®­îc phÇn th­ëng 50w.")
			AddCredit(getcredit) -- ÕâÀïµÃÉùÍû
			AddNormalItem(3,83,0,1,0,0)
			Msg2Player("B¹n nhËn ®­îc mét Ngäc tû.")
			AddGlobalCountNews("<color=green>"..playername.."<color> nhËn ®­îc phÇn th­ëng Ngäc tû",1)
			DeleteSiegeWeapon(carriageindex)
			SetGlobalValue(422,0)
			SetGlobalValue(423,0)
			SetGlobalValue(424,0)
		 else
		      Talk(1,"no",11404)
		 end;
	end;
end;
		      

function no()
		CloseDialog()
end;
