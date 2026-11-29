--description: Ô¶¹ÅÕ½³¡
--author: Óà½ð
--date: 3.31

function  main()
		if (GetTask(423)~=1)then 
			SetPos(2265,3002)
			Msg2Player("B¹n ®· vµo b¶n doanh cña phe Chu")
			SetFightState(0)
			SetPunish(0)
		else
			Msg2Player("Kh«ng ph¶i chiÕn binh cña bæn quèc xin miÔn vµo.")
		end;
end;
