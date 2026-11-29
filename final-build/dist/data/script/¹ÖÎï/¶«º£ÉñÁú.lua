--description:¶«º£ÉñÁú
--author: yichuan
--date: 2004/7/14

function OnDeath()
	UTask_Knight=GetTask(3)
	if(UTask_Knight==31)then
				AddEventItem(13)
				Msg2Player("LÊy ®­îc r©u cña ThÇn Long, cã thÓ ®Õn TriÒu Ca t×m Hå Hû MŞ.")
				SetTask(3,32)
				TaskNote(27,14)
	end;
end;
