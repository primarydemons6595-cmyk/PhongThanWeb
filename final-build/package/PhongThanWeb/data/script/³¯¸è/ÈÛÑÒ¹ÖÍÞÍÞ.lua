--description:ÈÛÑÒ¹ÖÍŞÍŞ-×°±¸Á¶»¯ÈÎÎñ
--author: chensong
--date: 2004/7/12

function OnDeath()
	UTask_cg_0 = GetTask(40);
	if (UTask_cg_0==21) and (HaveEventItem(31)>=1) then
		DelEventItem(31)
		AddEventItem(32)
		Msg2Player("Cã thÓ ®i t×m thÇy t­íng sè.")
		AddNote("Cã thÓ ®i t×m thÇy t­íng sè.")
		SetTask(40,22)
	elseif (UTask_cg_0>=17) and (UTask_cg_0<=20) and (HaveEventItem(31)>=1) then
		SetTask(40,UTask_cg_0+1)
	elseif (UTask_cg_0==8) and (HaveEventItem(31)>=1) then
		DelEventItem(31)
		AddEventItem(32)
		Msg2Player("Cã thÓ ®i t×m thÇy t­íng sè.")
		AddNote("Cã thÓ ®i t×m thÇy t­íng sè.")
		SetTask(40,15)
	elseif (UTask_cg_0<=7) and (UTask_cg_0>=6) then
		SetTask(40,i+1)
	end;
end;
	
