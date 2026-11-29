--¶ËÎç½Ú»î¶¯
--lixuewu 2005.06.06
--728 Ö÷Ïß²½Öè±äÁ¿


function main()
	local tasks = {
					{"Trùc tiÕp rêi khái","renwu1";show=0},
					{"KhuÊt Nguyªn","renwu2";show=0}
			}
	local task = GetTask(728)
	if((task==2)and(HaveNormalItem(3,85,0,0)>=1))then
		local str="C¸m ¬n! QuyÓn s¸ch nµy tÆng ng­¬i. N¬i ®©y rÊt nguy hiÓm, h·y mau rêi khái!"
		tasks[1].show=1
		if (GetLevel()>=30)then
			tasks[2].show=1
			str="Ta bŞ Táa Hån ch©u khèng chÕ nªn kh«ng thÓ tho¸t th©n, ng­¬i cã thÓ cøu ta kh«ng?"
		end;
		SayTask(str,tasks)
	elseif(task==3)then
		MsgBox("Ng­¬i ch­a lÊy l¹i Táa Hån ch©u µ? U Hån rÊt m¹nh, h·y ®i t×m ng­êi gióp!","no")
	elseif(task==9)then
		Earn(100000)
		AddOwnExp(GetLevel()*2000)
		AddNormalItem(6,0,130,1,0,0,0)
		AddNormalItem(6,0,131,1,0,0,0)
		AddNormalItem(6,0,132,1,0,0,0)
		AddNormalItem(6,0,133,1,0,0,0)
		AddNormalItem(6,0,135,1,0,0,0)
		AddNormalItem(6,0,136,1,0,0,0)
		AddNormalItem(6,0,137,1,0,0,0)
		AddNormalItem(6,0,138,1,0,0,0)
		SetTask(728,10)		--»î¶¯µ½´Ë½áÊø
		NewWorld(1,1523,3241)	--´«»Ø·âÉñÌ¨
		SetFightState(0)
		AddNormalItem(3,85,0,0,0,0)
		Talk(1,"no","Xin ®a t¹! Cuèi cïng linh hån ta còng ®­îc tù do! QuyÓn s¸ch nµy xin tÆng ng­¬i.")
--	elseif(task==7)then
--		Earn(400000)
--		SetTask(396,8)
--		Talk(1,"no","ÓÉÓÚĞÂ»î¶¯¿ª·Å¹ı³ÌÖĞ»¹´æÔÚÒ»Ğ©²»×ã£¬²¿·ÖÍæ¼Ò½øĞĞÍê³ÉÌá½»ÕûÌ×¡¶ÇüÔ­²Ğ¾í¡·ÈÎÎñÊ±£¬½ÇÉ«Êı¾İ´íÂÒ¡£ÏÖ¶Ô´íÂÒ½ÇÉ«½øĞĞ²¹³¥£¬¸øÄú´øÀ´µÄ²»±ãÎÒÃÇÉî±íÇ¸Òâ£¬Í¬Ê±¸ĞĞ»ËùÓĞÍæ¼ÒµÄ»ı¼«²ÎÓë¡£×¢£ºÍê³É´Ë²½Öè½«»ñµÃ40Íò½ğÇ®£»·ÇÊı¾İ´íÂÒÍæ¼ÒÎŞ·¨ÁìÈ¡²¹³¥¡£")
	else
		if(HaveNormalItem(3,85,0,0)>=1)then
			Talk(1,"no","Ng­¬i lµ ai? QuyÓn s¸ch nµy kh«ng ph¶i cña ng­¬i!")
		else
			MsgBox("Ng­¬i lµ ai? Ta lµ KhuÊt Nguyªn ng­êi n­íc Së. Ng­¬i nhÊt ®Şnh lµ gian tÕ cña n­íc TÇn. N­íc Së ta liªn kÕt víi n­íc kh¸c nhÊt ®Şnh cã thÓ diÖt TÇn. Sao ta l¹i ë ®©y?","no")
		end;
	end;
end;

--Ö±½ÓÀë¿ª
function renwu1()
	Earn(50000)
	local i=random(1,8)
	AddNormalItem(6,0,129+i,1,0,0,0)	--Ëæ»ú¸øÒ»¸öôÕ×Ó
	AddOwnExp(GetLevel()*1000)
	NewWorld(1,1523,3241)			--´«»Ø·âÉñÌ¨
	SetFightState(0)
	PolyMorph(-1,0,2,10,1800)
--	DelNormalItem(3,85,0,0)
	SetTask(728,10)			--»î¶¯µ½´Ë½áÊø
	Talk(1,"no","Chao «i! Xem ra sè ta ®· vËy, nhÊt ®Şnh ph¶i trÇm m×nh xuèng s«ng råi....")
end;

--ÏûÃğ¶ñ¹íÈÎÎñ
function renwu2()
	MsgBox("Trªn tÊm phï nµy cã linh hån, ®em nã ra ngoµi thµnh, U Hån yªu sÏ t×m ®Õn, ®ã lµ c¬ héi tèt nhÊt ®Ó tiªu diÖt nã!","yes_duanwu","no")
end;

--½ÓÊÜ¶ñ¹íÈÎÎñ
function yes_duanwu()
	SetTask(728,3)
	DelNormalItem(3,85,0,0)
	AddNormalItem(6,1,176,1,0,0,0)	--¸øÕĞ»êÆì
	PolyMorph(-1,0,2,10,1800)
	Talk(1,"no","Ta sÏ tËn lùc gióp «ng, h·y ®îi tin vui cña ta!")
end;

function no()
	CloseDialog()
end;