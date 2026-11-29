--description: Á¶Ò©ÂùÂùÊŞ-×°±¸Á¶»¯ÈÎÎñ
--author: chensong
--date: 2004/7/12

function OnDeath()
	UTask_cg_0 = GetTask(40);
	if (UTask_cg_0==1) then
		AddEventItem(31)
		Msg2Player("Cã thÓ ®Õn t×m thÇy t­íng sè.")
		AddNote("Cã thÓ ®Õn t×m thÇy t­íng sè.")
		SetTask(40,2)
	end;
end;
		
