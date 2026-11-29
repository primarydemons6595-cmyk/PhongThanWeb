--description: ´¢ÎïÏä
--author: yichuan
--date: 2004/5/12

function main(sel)

		if(GetTask(13)==2)or(GetTask(23)==2)or(GetTask(33)==2)then
				SetFightState(0)
				OpenBox(2);
		else
				Msg2Player("B¹n ch­a nhËn ®­îc sù cho phĞp sö dông r­¬ng chøa ®å.")
		end;
				SetRevPos(4,19)
				Msg2Player("B¹n ®· thiÕt lËp n¬i håi sinh t¹i Xi V­u mé.")
end;
