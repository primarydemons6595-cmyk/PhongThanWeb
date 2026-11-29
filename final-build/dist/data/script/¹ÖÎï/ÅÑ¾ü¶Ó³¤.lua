--description: ²É¿óÌìÎâÊŞ
--author: yichuan
--date: 2004/5/12

function OnDeath()
		UTask_14=GetTask(24);
		if(UTask_14==2)then
				AddEventItem(25)
				Msg2Player("NhËn ®­îc cuèc, quay vÒ t×m Sïng øng Loan phôc mÖnh.")
				TaskNote(10,2)
				SetTask(24,3)
		end;
end;
