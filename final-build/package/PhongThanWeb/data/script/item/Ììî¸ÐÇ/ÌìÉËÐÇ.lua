--description: tiangang
--author: yichuan
--date:2004/7/15

function  OnDeath(c)
		local id = 263
		if (GetTask(id)==0)then
			local task_val = GetTask(53)
			local task_step = GetByte(task_val, 2)
			local task_state = GetByte(task_val, 1)
			if(task_state==2)and(HaveEventItem(43)==1)and(floor(task_step/6)==floor((id-250)/6))then
				DelEventItem(43)
				AddEventItem(44)
				SetTask(53,SetByte(task_val,1,3))
				SetTask(id,1)
				Msg2Player("®· ®¸nh b¹i Thiªn Th­¬ng Tinh.")
			end
		end;
		DelNpc(c)
end;
