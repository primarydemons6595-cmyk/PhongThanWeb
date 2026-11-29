--description:æ—»Á ﬁ
--author: yichuan
--date: 2004/7/14

function OnDeath()
	UTask_xq_1=GetTask(51)
	local i=random(0,2)
	if(UTask_xq_1==3)and(i==0)then
				AddEventItem(37)
				Msg2Player("NhÀn Æ≠Óc m∂nh l≠u tinh, quay v“ g∆p ng≠Íi T©y V˘c")
				TaskNote(22,3)
				SetTask(51,4)
	end;
end;
