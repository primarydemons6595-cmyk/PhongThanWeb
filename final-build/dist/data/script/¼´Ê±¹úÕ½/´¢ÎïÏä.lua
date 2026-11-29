--description: ´¢ÎïÏä
--author: yichuan
--date: 2004/5/12

function main(sel)
		if ((GetTask(13)==2)or(GetTask(23)==2)or(GetTask(33)==2))and(GetTask(887)==1) then
				if(GetBuildingNum(16)>=1)then
						SetFightState(0)
						OpenBox(2);
				else
						Msg2Player("L·nh ®Þa nµy ch­a x©y Trïng sinh ®µi, kh«ng thÓ sö dông r­¬ng chøa ®å")
				end;
		else
				Msg2Player("B¹n ch­a nhËn ®­îc sù cho phÐp sö dông r­¬ng chøa ®å.")
		end;
end;
