--description: ÙÈÀÇ
--author: yangfeng
--date: 2005/10/21

function main()
	tasks = 
	{
		{"DiÖt ThiÕt Tinh","fengs";show=0}
	}
	if(GetTask(591)>1)and(GetTask(591)<=30)then
		tasks[1].show=1;
	end;
	if(GetTask(591)==1)and(HaveEventItem(113)>=1)then
		tasks[1].show=1;
	end;
	SayTask("V× cuéc sèng yªn b×nh cña b¸ t¸nh, dï cã ph¶i tan x­¬ng n¸t thŞt ta còng cam lßng.",tasks)
end;

function fengs()
	if(GetTask(591)==1)then
		if(HaveEventItem(113)>=1)then
			MsgBox("Tuy ®· cã linh d­îc, nh­ng <color=green>ThiÕt Tinh<color> vÉn léng hµnh. Ng­¬i cã c¸ch nµo trõ khö chóng kh«ng?","yes","no")
		else
			Talk(1,"no","V× cuéc sèng yªn b×nh cña b¸ t¸nh, dï cã ph¶i tan x­¬ng n¸t thŞt ta còng cam lßng.")
		end;
	elseif(GetTask(591)>=2)and(GetTask(591)<30)then
		Talk(1,"no","Loµi ThiÕt Tinh nµy rÊt lîi h¹i, tiÓu huynh ®Ö ph¶i cÈn thËn!")
	elseif(GetTask(591)==30)then
		wancheng()	
	end;
end;

function yes()
	if(HaveEventItem(113)>=1)then
		DelEventItem(113)
		SetTask(591,2)
		TaskNote(41,0)
		Msg2Player("B¾t 20 ThiÕt Tinh ®em vÒ cho YÓn Lang!")
		Talk(2,"no","Xin gióp ta giÕt <color=green>20 ThiÕt Tinh<color>","<color=green>"..GetName().."<color>: Lo¹i yªu thó ®ã ta nhÊt ®Şnh ph¶i diÖt trõ chóng!")
	end;
end;

function wancheng()
	SetTask(591,31)
	AddCredit(5)--ÉùÍû½±Àø
	local exp=GetNextExp()-GetExp()
		if(exp>=120000)then
		AddOwnExp(120000) --¾­Ñé½±Àø
	else
		AddOwnExp(exp) 
		AddOwnExp(120000-exp)
	end;
	TaskNote(41,2)
	Msg2Player("NhËn ®­îc 120000 ®iÓm kinh nghiÖm vµ 5 ®iÓm danh väng!")
	TopMessage("PhÇn th­ëng: <color=green>120000 ®iÓm kinh nghiÖm<color> vµ <color=green>5 ®iÓm danh väng!<color>")
	if(GetTask(590)==31)and(GetTask(589)==31)then
		TaskNote(35,25)
		Talk(1,"no","Ng­¬i thËt khiÕn c¶ bé téc ta ph¶i kİnh phôc! Chóc sím gÆp ®­îc <color=green>Thóc Di tr­ëng l·o<color>!")
	else
		Talk(1,"no","§· b¾t ®ñ 20 HuyÕt Yªu råi ­, ng­¬i thËt lµ dòng c¶m. Huynh ®Ö ta cßn ®ang chiÕn ®Êu víi ¸c thó, xin h·y ®i gióp hä!")
	end;
end;

function no()
	CloseDialog()
end;
