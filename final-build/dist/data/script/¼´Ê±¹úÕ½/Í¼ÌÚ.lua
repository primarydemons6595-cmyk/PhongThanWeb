function  main()
	
	opers = 
	{
		{"Th¨ng cÊp Thµnh thÞ","renwu1";show=0},
		{"Giíi thiÖu ®é phån vinh","renwu2";show=1}
	}
	if(IsHaveTongRight(14)==1)and(IsOwnerCity()==1)then
			opers[1].show=1;
	end;

	BuildingOperator("",opers)
end;

function  renwu1()
	local _,_,_,_,city_lvl=GetCityInfo()
	city_lvl = city_lvl + 1
		if(city_lvl==1)then
			MsgBox(" Thµnh thÞ cÊp 1 th¨ng lªn cÊp 2 cÇn <color=green>500w , 5w ®ång thau, 1w h­¬ng liÖu<color> vµ duy tr× ®é phån vinh trong <color=green>1 ngµy<color>. B¹n x¸c nhËn muèn th¨ng cÊp?","up","no")
--		elseif(city_lvl==2)then
--			MsgBox("¤G¯Å«°¥«¤É¯Å¤T¯Å«°¥«»Ý­n®ø¯Ó<color=green>1000¸U«°¥«ª÷¿ú¡A10¸U«°¥««C»É¡A1¸U«°¥«­»®Æ¡A1¸U«°¥«¤ì§÷<color>ÁÙ»Ý­n¦b<color=green>1¤Ñ<color>¤º«O«ù«Ü°ªªºÁcºa«×¡C³o¥i¤£¬O¤@¥ó¤p¨Æ°Ú¡A§A½T©w­n¤É¯Å¶Ü¡H","up","no")
--		elseif(city_lvl==3)then
--			MsgBox("¤T¯Å«°¥«¤É¯Å¥|¯Å«°¥«»Ý­n®ø¯Ó<color=green>2000¸U«°¥«ª÷¿ú¡A20¸U«°¥««C»É¡A1¸U«°¥«­»®Æ¡A1¸U«°¥«¤ì§÷¡A1¸U«°¥«¥ÈÅK<color>ÁÙ»Ý­n¦b<color=green>1¤Ñ<color>¤º«O«ù«Ü°ªªºÁcºa«×¡C³o¥i¤£¬O¤@¥ó¤p¨Æ°Ú¡A§A½T©w­n¤É¯Å¶Ü¡H","up","no")
		else
			MsgBox("T¹m thêi ch­a më thµnh thÞ cÊp 3. Kh«ng thÓ th¨ng cÊp!","no")
		end;
end;

function   renwu2()
		Talk(1,"no",11048)
end;

function  up()
	CityLevelUp(1)------ÊÔ×Å³ÇÊÐÉý¼¶(´ø¼ì²é×ÊÔ´ÊÇ·ñ³ä×ã)
	CloseDialog()
end;

function  no()
	CloseDialog()
end;
