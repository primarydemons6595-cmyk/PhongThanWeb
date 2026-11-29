--description: Ê§×ÙµÄ×åÈË-Ãç½®¡¢¾ŞÂ¹¡¢ÓÎ»ê¹Ø
--author: yichuan
--date: 2004/7/9

function main()
	UTask_24 = GetTask(34);
	jishu = GetTask(340);
	if (UTask_24==7)  then
			Talk(3,"","Cuèi cïng ®· t×m ra ng­¬i, bŞ th­¬ng kh«ng nhÑ. May mµ cã thuèc thÇn cña H×nh Thiªn, ®Ó ta gióp ng­¬i b«i thuèc tr­íc ®·!","Khô! Khô! C¸m ¬n b¹n trÎ! Xin gióp ta t×m nh÷ng ng­êi cßn l¹i, hä cÇn sù gióp ®ì h¬n ta!","§­îc råi! Ta ®i t×m nh÷ng ng­êi mÊt tİch kh¸c ®©y!")--Ê§×ÙµÄ×åÈË¶Ô»°Íêºó×Ô¶¯ÏûÊ§
			Msg2Player("T×m ®­îc mét ng­êi mÊt tİch.")
			AddNote("T×m ®­îc mét ng­êi mÊt tİch.")
			SetTask(340,jishu+1)
			KillNpcByIdx(DialogNpcIdx)

	else
			Say("§au qu¸! Cù thó lµm ta bŞ th­¬ng qu¸ nÆng kh«ng thÓ cö ®éng. Ta cÇn thuèc cña <color=red>H×nh Thiªn<color> míi cã thÓ cÇm ®­îc vÕt th­¬ng. Xin h·y gióp ta!",0)
	end;
end;

function  OnDeath()
end;
