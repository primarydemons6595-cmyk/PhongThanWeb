--description: Ä§ÀñÊÙ
--author: yangfeng
--date: 2005/10/18

function main()
	tasks =
		{
			{"NhËp §«ng Di","dyfj";show=0},
			{"Thè n¹n","ershu";show=0}
		}
	if(GetTask(597)==9)then
		tasks[1].show=1
	elseif(GetTask(597)==12)or(GetTask(597)==13)then
		tasks[2].show=1
	end;
	SayTask("Ta lµ mét trong 4 ®¹i t­íng trÊn gi÷ ¶i Giai Méng, cã 4 huynh ®Ö ta ë ®©y. Bän §«ng Di ®õng mong tiÕn vµo nöa b­íc.",tasks)
end;

function dyfj()
	if(GetTask(597)==9)then
		Talk(2,"no","<color=green>"..GetName().."<color>: Th«ng ®¹o gi÷a ¶i Giai Méng víi Trung nguyªn bŞ t¾c nghÏn, Cöu C«ng lÖnh cho t¹i h¹ thu thËp t×nh h×nh §«ng Di.","Giao chiÕn nöa th¸ng, qu©n Di ®· t¹m thêi bŞ ®Èy lui. Ta ®· phong táa th«ng ®¹o, ng­¬i cã thÓ ®i hái <color=green>3 vŞ huynh ®Ö<color> cña ta vÒ qu©n t×nh cña <color=red>§«ng Di<color>.")
		SetTask(597,10)
		SetTask(585,1)
		AddCredit(10)--ÉùÍû½±Àø
		AddOwnExp(2000) --¾­Ñé½±Àø
		Msg2Player("NhËn ®­îc 1000 ®iÓm kinh nghiÖm vµ 10 ®iÓm danh väng!")
		TopMessage("PhÇn th­ëng: <color=green>1000 ®iÓm kinh nghiÖm<color> vµ <color=green>10 ®iÓm danh väng<color>!")
		TaskNote(35,10)
		Msg2Player("§Õn gÆp c¸c huynh ®Ö kh¸c!")
	end;
end;

function ershu()
	if(GetTask(597)==12)then
		MsgBox("Ta sÏ gióp ng­¬i! Nh­ng h·y ®i b¾t <color=red>10 Phi Thè<color> cho Hoa Hå §iªu cña ta ¨n tr­íc ®·! Phi Thè th­êng xuÊt hiÖn trªn <color=red>Khai Minh ®¶o<color>!","yes","no")
	elseif(GetTask(597)==13)then
		if(GetTask(586)>0)then
			Talk(1,"no","Ch­a b¾t ®­îc Phi Thè? B¶n lÜnh cña ng­¬i nh­ thÕ sao ta yªn t©m ®Ó ng­¬i th©m nhËp Di téc?")
		elseif(GetTask(586)==0)then
			SetTask(597,14)
			TaskNote(35,14)
			AddCredit(5)--ÉùÍû½±Àø
			local exp=GetNextExp()-GetExp()
			if(exp>=200000)then
				AddOwnExp(200000) --¾­Ñé½±Àø
			else
				AddOwnExp(exp) 
				AddOwnExp(200000-exp)
			end;
			Msg2Player("NhËn ®­îc 20w ®iÓm kinh nghiÖm vµ 5 ®iÓm danh väng!")
			TopMessage("PhÇn th­ëng: <color=green>20w ®iÓm kinh nghiÖm<color>, <color=green>5 ®iÓm danh väng<color>!")
			Msg2Player("T×m VÖ binh thµnh m«n ®Ó rêi ¶i!")
			Talk(1,"no","Qu¶ nhiªn lµ anh hïng xuÊt thiÕu niªn! Ta ®· nãi víi <color=green>VÖ binh thµnh m«n<color> råi, ng­¬i cã thÓ rêi ¶i!")
		end;
	end;
end;

function yes()
	if(GetTask(597)==12)then
		SetTask(597,13)
		TaskNote(35,13)
		SetTask(586,10)
		Msg2Player("NhËn nhiÖm vô b¾t 10 Phi Thè!")
		CloseDialog()
	end;
end;
function no()
		CloseDialog()
end;
