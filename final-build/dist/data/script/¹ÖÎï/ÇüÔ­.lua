--¶ËÎç½Ú»î¶¯
--lixuewu 2005.06.06
--396 Ö÷Ïß²½Öè±äÁ¿
--397 ÁÔÉ±¹ÖÎïµÄÖÖÀà£¬È¡Öµ"ÎäÊ¿¹ê=1","»ðÓã=2","Ìú¿øÓã=3","Ë®²Î=4","ÃÀÅ®°ö=5","¿ªÃ÷Éñ=6"
--398 ÁÔÉ±¹ÖÎï¼ÆÊý

function main()
	local tasks = {
					{"Trùc tiÕp rêi khái","renwu1";show=0},
					{"KhuÊt Nguyªn","renwu2";show=0}
			}
	local task = GetTask(396)
	if((task==4)and(HaveNormalItem(3,85,0,0)>=1))then
		local str="QuyÓn s¸ch nµy ng­¬i tõ ®©u mµ cã? Së V­¬ng? Sao ng­¬i l¹i hå ®å nh­ thÕ. S¸ch nµy cßn n­íc Së sÏ diÖt vong. N¬i ®©y rÊt nguy hiÓm, mau rêi khái!"
		tasks[1].show=1
		if (GetLevel()>=30)then
			tasks[2].show=1
			str="Mong ng­¬i cã thÓ gióp ta tho¸t khái n¬i nµy, cho dï lµ oan hån, ta còng sÏ phï hé cho n­íc ta. Ng­¬i cã b»ng lßng gióp ta?"
		end;
		SayTask(str,tasks)
	elseif(task==5)then
		MsgBox("Ph¶i diÖt ®ñ 49 con míi cã thÓ gióp ta tho¸t n¹n.","no")
	elseif(task==6)then
		Earn(200000)
		AddOwnExp(GetLevel()*4000)
		AddNormalItem(6,0,130,1,0,0,0)
		AddNormalItem(6,0,131,1,0,0,0)
		AddNormalItem(6,0,132,1,0,0,0)
		AddNormalItem(6,0,133,1,0,0,0)
		AddNormalItem(6,0,135,1,0,0,0)
		AddNormalItem(6,0,136,1,0,0,0)
		AddNormalItem(6,0,137,1,0,0,0)
		AddNormalItem(6,0,138,1,0,0,0)
		local  x,y,id=GetPos()
		local i=random(1,4)
		local pos = {{x=1849,y=3429},{x=1857,y=3442},{x=1845,y=3446},{x=1834,y=3468}}
		AddNpc(61, 60, id, pos[i].x*32, pos[i].y*32)
		SetTask(396,8)
		Talk(1,"no","§©y lµ thï lao cña ng­¬i, h·y mau rêi khái ®©y, tªn gian thÇn Th­îng Quan ®¹i phu s¾p ra råi.")
	elseif(task==7)then
		Earn(400000)
		SetTask(396,8)
		Talk(1,"no","Do ho¹t ®éng míi cßn nhiÒu bÊt cËp, mét sè ng­êi ch¬i ®­a phôc mÖnh nhiÖm vô tr¶ s¸ch cho KhuÊt Nguyªn. §Ó ®Òn bï chóng t«i xin tÆng nh÷ng nh©n vËt hîp lÖ ch­a thùc hiÖn ®­îc nhiÖm vô nµy 40w. Nh÷ng nh©n vËt kh«ng hîp lÖ sÏ kh«ng ®­îc tÆng tiÒn. C¶m ¬n quý kh¸ch ®· ñng hé")
	else
		if(HaveNormalItem(3,85,0,0)>=1)then
			Talk(1,"no","Ng­¬i lµ ai? QuyÓn s¸ch nµy kh«ng ph¶i cña ng­¬i!")
		else
			MsgBox("Ng­¬i lµ ai? Ta lµ KhuÊt Nguyªn ng­êi n­íc Së. Ng­¬i nhÊt ®Þnh lµ gian tÕ cña n­íc TÇn. N­íc Së ta liªn kÕt víi n­íc kh¸c nhÊt ®Þnh cã thÓ diÖt TÇn. Sao ta l¹i ë ®©y?","no")
		end;
	end;
end;

--Ö±½ÓÀë¿ª
function renwu1()
	Earn(200000)
	AddOwnExp(GetLevel()*2000)
	DelNormalItem(3,85,0,0)
	SetTask(396,8)
	Talk(1,"no","Chao «i! Xem ra sè ta ®· vËy, nhÊt ®Þnh ph¶i trÇm m×nh xuèng s«ng råi....")
end;

--ÏûÃðÐ¡¹íÈÎÎñ
function renwu2()
	--Ç°ÃæµÄÅÐ¶Ï±£Ö¤GetLevel´óÓÚµÈÓÚ30£¬¼´ÒÔÏÂ±í´ïÊ½²»´æÔÚ¸ºÖµ
	local level = floor((GetLevel()-30)/5)+1
	if(level>6)then
		level=6
	end
	local name = {"Lôc Quy","Háa Ng­","ThiÕt Ng­","H¶i S©m","Ngäc N÷","TiÔn §ao thÇn"}
	MsgBox("Ng­¬i thËt sù muèn gióp ta ­? Xung quanh ®Òu lµ tiÓu hån cña Th­îng Quan ®¹i phu ph¸i ®Õn, ng­¬i ph¶i diÖt trõ 49 tªn"..name[level]..", ta míi cã thÓ tho¸t n¹n.","yes","no")
end;

--½ÓÊÜÏûÃðÐ¡¹íÈÎÎñ
function yes()
	local level = floor((GetLevel()-30)/5)+1
	if(level>6)then
		level=6
	end
	SetTask(396,5)
	SetTask(397,level)
	SetTask(398,0)
	DelNormalItem(3,85,0,0)
	Talk(1,"no","Ta sÏ tËn lùc gióp «ng, h·y ®îi tin vui cña ta!")
end;

function no()
	CloseDialog()
end;
