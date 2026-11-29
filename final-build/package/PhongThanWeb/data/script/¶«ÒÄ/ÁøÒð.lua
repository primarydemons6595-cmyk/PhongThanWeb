--description: ÁøÒğ
--author: yangfeng
--date: 2005/10/21

function main()
	tasks = 
	{
		{"Tiªn Th¶o lé ","yixs";show=0}
	}
	if(GetTask(597)==17)or(GetTask(597)==20)then
		tasks[1].show=1;
	end;
	SayTask("So víi c¶nh tranh giµnh chĞm giÕt lÉn nhau cña c¸c ng­¬i, cuéc sèng cña Man nh©n bän ta tù do h¬n nhiÒu!",tasks)
end;

function yixs()
	if(GetTask(588)==2)or(GetTask(588)==5)then
		if(HaveNormalItem(3,73,0,0)>=1)and(HaveNormalItem(3,74,0,0)>=1)and(HaveNormalItem(3,75,0,0)>=1)and(HaveNormalItem(3,76,0,0)>=1)then
			hecheng()
		else
			Talk(1,"no","Xem ra 4 lo¹i hoa ë §«ng Di qu¶ nhiªn khã t×m, ta còng hÕt c¸ch ®Ó chÕ Tiªn Th¶o Lé.")
		end;
	elseif(GetTask(588)==1)or(GetTask(588)==4)then
		MsgBox("Thóc Di tr­ëng l·o b¶o ng­¬i ®Õn? <color=yellow>Tiªn Th¶o Lé<color> ph¶i dïng b¸ch th¶o chÕ thµnh, chØ lµ ®Êt n¬i ®©y bŞ ma thó ph¸ ho¹i nªn rÊt khã T×m hoa cá.","yes","no")
	end;
end;

function yes()
	SetTask(588,GetTask(588)+1)
	Talk(1,"no","Muèn lµm <color=red>Tiªn Th¶o Lé<color> cÇn <color=red>Mai, Lan, Tróc, Cóc<color>, ta ë ®©y chê tin vui cña ng­¬i!")
	TaskNote(37,0)
	Msg2Player("Gióp LiÔu Nh©n t×m Mai Lan Tróc Cóc!")
end;

function hecheng()
	if(HaveNormalItem(3,73,0,0)>=1)and(HaveNormalItem(3,74,0,0)>=1)and(HaveNormalItem(3,75,0,0)>=1)and(HaveNormalItem(3,76,0,0)>=1)then
		DelNormalItem(3,73,0,0)
		DelNormalItem(3,74,0,0)
		DelNormalItem(3,75,0,0)
		DelNormalItem(3,76,0,0)
		AddEventItem(111)	--¸øÏÉ²İÂ¶
		SetTask(597,GetTask(597)+1)
		TaskNote(37,1)
		Talk(2,"no","Kh«ng ngê ng­¬i ®· t×m ®­îc Mai, Lan, Cóc, Tróc. H·y ®îi mét l¸t! Ta ®i chÕ Tiªn Th¶o Lé ®©y!","Tiªn Th¶o lé ®· chÕ luyÖn thµnh c«ng!")
		Msg2Player("NhËn ®­îc Tiªn Th¶o lé!")
		AddCredit(5)--ÉùÍû½±Àø
		local exp=GetNextExp()-GetExp()
		if(exp>=100000)then
			AddOwnExp(100000) --¾­Ñé½±Àø
		else
			AddOwnExp(exp) 
			AddOwnExp(100000-exp)
		end;
		Msg2Player("NhËn ®­îc 10w ®iÓm kinh nghiÖm vµ 5 ®iÓm danh väng!")
		TopMessage("PhÇn th­ëng: <color=green>10w ®iÓm kinh nghiÖm<color> vµ <color=green>5 ®iÓm danh väng<color>!")
		if(GetTask(597)==21)then
			TaskNote(35,22)			--21Íê³ÉÈÎÎñ¡£ÏñÊåÒÄ¸´Ãü
		Msg2Player("Quay vÒ phôc mÖnh YÓn Thóc Di!")
		end;
	end;
end;

function no()
	CloseDialog()
end;
