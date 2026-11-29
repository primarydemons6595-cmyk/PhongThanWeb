--description: ´¢ÎïÏä
--author: yujin
--date: 2005/10/23


function main()

		if(GetTask(13)==2)or(GetTask(23)==2)or(GetTask(33)==2)then
				SetFightState(0)
				OpenBox(2);
		else
				Msg2Player("B¹n ch­a nhËn ®­îc sù cho phĞp sö dông r­¬ng chøa ®å.")
		end;

end;
