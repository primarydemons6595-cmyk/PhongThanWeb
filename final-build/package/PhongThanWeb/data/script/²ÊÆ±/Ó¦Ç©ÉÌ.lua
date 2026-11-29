--description: Î÷Æç¡ª¡ªÓ¦Ç©¹ÜÀíÔ±
--author: chensong
--date: 2004/7/14

function main()
	--UTask_cp_0 = GetTask(70);
		Say(11109,2,"Mua 1 l¸ th¨m/yes_1","Mua 5 l¸ th¨m/yes_5")
end;

function yes_1()
	local  thisnumber=GetTask(136)
	SetTask(136,thisnumber+1)
	if (GetLevel()>=5)then
		if (GetCash()>=1000) then
			Talk(1,"no",11110)
			Pay(1000)
			AddNormalItem(6,1,12,1,0,0,0)
		else
			Talk(1,"no",11111)
		end;
	else
		Talk(1,"no",11112)
	end;
end;

function yes_5()
	local  thisnumber=GetTask(136)
	SetTask(136,thisnumber+5)
	if (GetLevel()>=5)then
		if (GetCash()>=5000) then
			Talk(1,"no",11113)
			Pay(5000)
			AddNormalItem(6,1,12,1,0,0,0)
			AddNormalItem(6,1,12,1,0,0,0)
			AddNormalItem(6,1,12,1,0,0,0)
			AddNormalItem(6,1,12,1,0,0,0)
			AddNormalItem(6,1,12,1,0,0,0)
		else
			Talk(1,"no",11111)
		end;
	else
		Talk(1,"no",11114)
	end;
end;

function no()
		CloseDialog()
end;
