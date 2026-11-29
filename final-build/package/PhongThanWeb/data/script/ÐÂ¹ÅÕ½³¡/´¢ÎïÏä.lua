--description: Ô¶¹ÅÕ½³¡´¢ÎïÏä
--author: »ÆÁÁ
--date: 2005-04-27

function main()

		if(GetTask(13)==2)or(GetTask(23)==2)or(GetTask(33)==2)then
				SetFightState(0)
				OpenBox(2);
		else
				Msg2Player("B¹n ch­a nhËn ®­îc sù cho phĞp sö dông r­¬ng chøa ®å.")
		end;
end;

function no()
		CloseDialog()
end;
