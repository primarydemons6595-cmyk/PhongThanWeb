--description: °×ÒÄ
--author: yangfeng
--date: 2005/10/19

function main()
	strings={
		"Ha ha!",
		"<color=green>"..GetName().."<color>: &%*%*%",
		"Ta sím biÕt ng­¬i sÏ ®Õn! Ta nãi víi cha ta: §«ng Di s¾p xuÊt hiÖn 1 vŞ anh hïng gióp chóng ta gi¶i nguy!",
		"<color=green>"..GetName().."<color>: §· x¶y ra chuyÖn g× vËy?"
		}
	tasks = 
		{
		 {"Trang kÕ","main";show=0},
		 {"Di Nguy","weinan";show=0}
		}
	if(GetTask(597)==15)then
		local sel=GetTask(595)+1
		if(sel<4)then
			tasks[1].show=1;
		elseif(sel==4)then
			tasks[2].show=1;
		end;
		SayTask(strings[sel],tasks)
		if(sel<=3)then
			SetTask(595,GetTask(595)+1)
		end;
	else
		Talk(1,"no","§«ng Di chóng ta kh«ng ph¶i d©n téc hiÕu chiÕn. V× sù sinh tån, téc tr­ëng ®· l·nh ®¹o chóng ta chèng l¹i ngo¹i x©m! ")
	end;
end;

function weinan()
	SetTask(595,0)
	MsgBox("Cha ta lµ <color=green>YÓn B¸ İch<color>, lµ téc tr­ëng §«ng Di. Tr¸ng sÜ ®Õn tõ Trung thæ kiÕn thøc uyªn b¸c, l¹i cã lßng nh©n ¸i, nhÊt ®Şnh sÏ gióp chóng t«i tho¸t khái khã kh¨n nµy. Cã muèn gÆp cha ta kh«ng?","yes","no")
end;

function yes()
	SetTask(597,16)	
	TaskNote(35,17)
	Talk(1,"no","§­îc! Cha ta ®ang cïng c¸c Tr­ëng l·o dù tiÖc, ng­¬i h·y ®Õn ®i, hä nhÊt ®Şnh sÏ hoan nghªnh ng­¬i!")
end;

function no()
	SetTask(595,0)
	CloseDialog()
end;
