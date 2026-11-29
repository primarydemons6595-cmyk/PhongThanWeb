--description:Í¼Êé¹İ-Ã÷Öé°µÍ¶ÈÎÎñ
--author: chensong
--date: 2004/7/13

function main()
	Say("Ta cã mét sè MËt tŞch cao cÊp, ng­¬i muèn mua kh«ng?",3,"[<color=red>TiÕp tôc<color> nhiÖm vô Minh Chu ¸m §Çu - §¼ng cÊp yªu cÇu: 23]/renwu1","Mua/yes","KÕt thóc ®èi tho¹i/no")
end;

function  renwu1()
	UTask_cg_1 = GetTask(41);
	if (UTask_cg_1==2) and (HaveEventItem(33)>=1) then
		Talk(2,"","§Şnh H¶i B¶o ch©u sao xÊu xİ thÕ nµy?","§Ó ta xem! Kú l¹ thËt tr­íc giê ta ch­a thÊy hiÖn t­îng nµy bao giê, ng­¬i thö ®Õn Ngäc H­ Cung hái Cï L­u T«n xem sao!")
		SetTask(41,3)
		Msg2Player("ChuÈn bŞ ®Õn Ngäc H­ Cung hái Cï L­u T«n vÒ chuyÖn §Şnh H¶i B¶o ch©u.")
		AddNote("ChuÈn bŞ ®Õn Ngäc H­ Cung hái Cï L­u T«n vÒ chuyÖn §Şnh H¶i B¶o ch©u.")
	elseif (UTask_cg_1>=3)  then
				Say("Cï L­u T«n nhÊt ®Şnh biÕt nguyªn nh©n kh«ng ph¸t s¸ng cña viªn §Şnh H¶i B¶o ch©u.",0)
	else
				Say("ChuyÖn trªn ®êi kh«ng cã g× lµ kh«ng thÓ",0)
	end;
end;

function yes()
		Sale(14);
end;

function no()
end;
