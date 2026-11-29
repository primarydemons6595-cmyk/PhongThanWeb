--description:¶«Ê©ÊÞ
--author: yichuan
--date: 2004/7/8

function OnDeath()
	UTask_xq_0=GetTask(50);
	if(UTask_xq_0==5)and(GetTask(52)==1)then
				local  i=random(1,3)
				if(i==1)then
						AddEventItem(40)
						Msg2Player("§· nhËn ®­îc C«n L«n kÝnh.")
						SetTask(52,2)
				end;
	end;
end;
