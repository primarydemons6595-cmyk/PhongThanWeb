--description: Ä§Àñº£
--author: yangfeng
--date: 2005/10/18

function main()
	tasks =
		{
			{"Di tøc","junqing";show=0},
		}
	if(GetTask(597)==10)then
		if(GetTask(585)~=4)and(GetTask(585)~=5)and(GetTask(585)~=9)then
			tasks[1].show=1
		end;
	end;
	SayTask("Ta lµ mét trong 4 ®¹i t­íng trÊn gi÷ ¶i Giai Méng, cã 4 huynh ®Ö ta ë ®©y. Bän §«ng Di ®õng mong tiÕn vµo nöa b­íc.",tasks)
end;

function junqing()
	SetTask(585,GetTask(585)+3)
	AddCredit(5)--ÉùÍû½±Àø
	AddOwnExp(2000) --¾­Ñé½±Àø
	Msg2Player("NhËn ®­îc 2000 ®iÓm kinh nghiÖm vµ 5 ®iÓm danh väng!")
	TopMessage("PhÇn th­ëng: <color=green>2000 ®iÓm kinh nghiÖm<color> vµ <color=green>5 ®iÓm danh väng<color>!")
	if(GetTask(585)~=10)then
		Talk(2,"no","Qu©n §«ng Di nöa th¸ng tr­íc ®ét nhiªn xuÊt hiÖn tr­íc quan ¶i. Nh­ng xem bän chóng rÊt mÖt mâi! ThËt lµ kú l¹!","Ta chØ biÕt bÊy nhiªu! Ng­¬i ®i hái thªm c¸c huynh ®Ö cña ta xem!")
	else
		SetTask(597,11)
		TaskNote(35,11)
		Talk(2,"no","Qu©n §«ng Di nöa th¸ng tr­íc ®ét nhiªn xuÊt hiÖn tr­íc quan ¶i. Nh­ng xem bän chóng rÊt mÖt mâi! ThËt lµ kú l¹!","Thu thËp t×nh h×nh ®· xong, mau vÒ håi b¸o <color=green>§Æng Cöu C«ng<color>")
		Msg2Player("Håi b¸o §Æng Cöu C«ng!")
	end;
end;

function no()
		CloseDialog()
end;
