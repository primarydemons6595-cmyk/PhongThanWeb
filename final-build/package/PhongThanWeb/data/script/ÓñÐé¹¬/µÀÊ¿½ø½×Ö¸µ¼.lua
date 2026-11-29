--description: ½ø½×Ö¸µ¼-³ç³Ç°ïÖúNPC
--author: yichuan
--date: 2004/5/14

function main()
	tasks = 
	{
		{"Tu luyÖn","org";show=1},
		{"ChuyÓn tiÕp","quest";show=1},
		{"Trß chuyÖn","battle";show=1},
		{"Thó c­ìi","heal";show=1},
		{"Nguyªn liÖu","ma";show=1}
	}
	if(GetPlayerType() == 1) then
			SayTask(10563,tasks)
	else
			Talk(1,"no",10564)
	end;
end;

function org()
	Talk(1,"check",10193)
end;

function quest()
	Talk(1,"check",10194)
end;

function battle()
	Talk(1,"check",10195)
end;

function heal()
	Talk(1,"check",10565)
end;

function no()
		CloseDialog()
end;

function   check()
		MsgBox(10197,"no")
end;

function   ma()
			tasks1 = 
			{
				{"§o¶n KiÕm","dj";show=1},
				{"M¶nh Gi¸p","sj";show=1},
				{"B¨ng c¬","bj";show=1},
				{"Ngäc cèt","yg";show=1},
				{"MÆt Quû","gm";show=1},
				{"Háa vò","hy";show=1},
			}
		SayTask(10198,tasks1)
end;

function   dj()
		MsgBox(10199,"main")
end;

function  sj()
		MsgBox(10200,"main")
end;

function   bj()
		MsgBox(10201,"main")
end;

function   yg()
		MsgBox(10202,"main")
end;

function   gm()
		MsgBox(10203,"main")
end;

function   hy()
		MsgBox(10204,"main")
end;	
