--description: Ä§ÀñÊÙ
--author: yangfeng
--date: 2005/10/18


function main()
	tasks =
		{
			{"Gi¸n ®iÖp","sryj";show=0}
		}
	if (GetTask(597)>=14) then
		tasks[1].show=1
	end;
	SayTask("Kh«ng cã lÖnh cña Ma LÔ Thä t­íng qu©n, kh«ng ai ®­îc phÐp rêi ¶i",tasks)
end;

function sryj()
	MsgBox("Ta nghe Ma t­íng qu©n nãi ng­¬i ®­îc phÐp rêi ¶i! Ng­¬i muèn vµo l·nh ®Þa cña §«ng Di?","yes","no")
end;

function yes()
	NewWorld(73,1616,3758);
	SetFightState(1)
	CloseDialog()
end;

function no()
	CloseDialog()
end;
