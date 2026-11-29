--description: ÙÈ·ç
--author: yangfeng
--date: 2005/10/21

function main()
	tasks = 
	{
		{"Hoµn Linh §¬n","yixs";show=0}
	}


	if(GetTask(597)==17)or(GetTask(597)==18)then
		tasks[1].show=1;
	end;
	SayTask("Nh×n thÊy huynh ®Ö bŞ ma thó giÕt, nh­ng kh«ng ®ñ ®¬n d­îc ®Ó cøu hä! Ta thËt ®au lßng.",tasks)
end;

function yixs()
	if(GetTask(588)==4)or(GetTask(588)==5)then
		if(HaveNormalItem(1,5,0,1)>=3)and(HaveNormalItem(1,2,0,1)>=3)then
			hecheng()
		else
			Talk(1,"no","Nh÷ng vËt liÖu ®ã ë vïng §«ng Di nµy thËt hiÕm, ta ch¼ng cßn c¸ch nµo ®Ó bµo chÕ ®­îc Hoµn Linh §¬n.")
		end;
	elseif(GetTask(588)==1)or(GetTask(588)==2)then
		MsgBox("Thóc Di sai ng­¬i ®Õn µ? Ta ®ang rÊt cÇn <color=yellow>Hoµn Linh §¬n<color> ng­¬i cã thÓ gióp ta t×m mét İt kh«ng?","yes","no")
	end;
end;

function yes()
	SetTask(588,GetTask(588)+3)
	Talk(1,"no","<color=yellow>Hoµn Linh §¬n<color> ®­îc bµo chÕ tõ<color=yellow> §¹i Hoµn §¬n vµ §¹i Hång ®¬n<color>. Ta ®îi tin vui cña ng­¬i ®©y!")
	TaskNote(38,0)
	Msg2Player("Gióp YÓn Phong t×m §¹i Hoµn §¬n, §¹i Hång §¬n.")
end;

function hecheng()
	if(HaveNormalItem(1,2,0,1)>=3)and(HaveNormalItem(1,5,0,1)>=3)then
		for i=1,3 do
			DelNormalItem(1,2,0,1)
			DelNormalItem(1,5,0,1)
		end;
		AddEventItem(112)				--Add»¹Áéµ¤
		SetTask(597,GetTask(597)+3)
		Talk(2,"no","Kh«ng ngê ng­¬i t×m ®ñ c¸c vËt liÖu nhanh ®Õn vËy! §îi mét chót, ta sÏ bµo chÕ thuèc ngay ®©y!","<color=yellow>Hoµn Linh §¬n<color> ®· bµo chÕ xong, xin nhËn lÊy!")
		Msg2Player("NhËn ®­îc Hoµn Linh §¬n!")
		AddCredit(5)--ÉùÍû½±Àø
		TaskNote(38,1)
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
