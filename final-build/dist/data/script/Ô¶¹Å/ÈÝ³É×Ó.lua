--description: ÈÝ³É×Ó
--author: yichuan
--date:2004/7/29

function main()
	tasks = 
	{
		{"Quay vÒ Diªu Tr×","renwu1";show=1},
		{"§i Qu©n doanh ThÇn N«ng","renwu2";show=1},
		{"§i Qu©n doanh Hiªn Viªn","renwu3";show=1},
		{"§i Qu©n doanh Xi V­u","renwu4";show=1}
	}
	SayTask(10595,tasks)
end;

function  renwu1()
	MsgBox(10596,"hui","no")
end;

function  renwu2()
	MsgBox(10597,"v1","no")
end;

function  renwu3()
	MsgBox(10598,"v2","no")
end;

function  renwu4()
	MsgBox(10599,"v3","no")
end;

function  hui()
				CloseDialog()
				NewWorld(52,1522,3224)
				SetFightState(0)
				SetPunish(1)
				SetRevPos(52,197)
				Msg2Player("B¹n ®· thiÕt lËp ®iÓm håi sinh t¹i Diªu Tr×.")
end;

function  no()
		CloseDialog()
end;

function  v1()
CloseDialog()
				local i=random(1,3)
				if ( i==1)then
						NewWorld(64,1568,3088)
				end;
				if(i==2)then
						NewWorld(64,1592,3081)
				end;
				if(i==3)then
						NewWorld(64,1557,3106)
				end;
				SetFightState(1)
end;

function  v2()
CloseDialog()
				local i=random(1,3)
				if ( i==1)then
						NewWorld(64,1411,3216)
				end;
				if(i==2)then
						NewWorld(64,1407,3232)
				end;
				if(i==3)then
						NewWorld(64,1421,3216)
				end;
				SetFightState(1)
end;

function  v3()
CloseDialog()
				local i=random(1,3)
				if ( i==1)then
						NewWorld(64,1789,3239)
				end;
				if(i==2)then
						NewWorld(64,1788,3260)
				end;
				if(i==3)then
						NewWorld(64,1780,3223)
				end;
				SetFightState(1)
end;
