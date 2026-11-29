function  main()

	opers = 
	{
	
		{"Xem thu’ su t cÒa l∑nh Æﬁa","renwu2";show=0},
		{"ßi“u chÿnh thu’ su t l∑nh Æﬁa","renwu3";show=0},
		{"ßi”u chÿnh tµi nguy™n l∑nh Æﬁa","renwu4";show=0},
		{"Thuy’t minh ki’n trÛc","sm";show=0}
	}

	if(IsOwnerCity()==1)then
			opers[1].show=1;
	end;
	if(IsHaveTongRight(15)==1)and(IsOwnerCity()==1)then
			opers[2].show=1;
	end;
	if(IsHaveTongRight(13)==1)and(IsOwnerCity()==1)then
			opers[3].show=1;
	end;

	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11042)
end;



function  renwu2()
	CloseDialog()
	tasks=
	{
		{"Thu’ su t Th≠¨ng Æi’m","shui1";show=1},
		{"Thu’ giao dﬁch","shui2";show=1},
		{"Sˆa thu’ su t","shui3";show=1}
	}
	SayTask(11043,tasks)
end;

function  no()
		CloseDialog()
end;

function shui1()
		CloseDialog()
		local  n=GetCityRate(1)
		local x,y,z=GetCityInfo()
                Talk(1,"no",""..x.."Thu’ Th≠¨ng Æi’m cÒa thµnh hi÷n lµ <color=green> "..n.." %<color>")
end;

function shui2()
		CloseDialog()
		local  n=GetCityRate(2)
		local x,y,z=GetCityInfo()
		Talk(1,"no",""..x.."Thu’  giao dﬁch cÒa thµnh hi÷n lµ <color=green> "..n.." %<color>")
end;

function shui3()
		CloseDialog()
		local  n=GetCityRate(3)
		local x,y,z=GetCityInfo()
		Talk(1,"no",""..x.."Thu’ mÌi cÒa thµnh hi÷n lµ <color=green> "..n.." %<color>")
end;

function renwu3()
		CloseDialog()
		OpenCityRateDialog()
end;

function   renwu4()
		CloseDialog()
		MsgBox("MuËn Chuy”n ti“n l∑nh Æﬁa qua Thµnh thﬁ?","tc","no")	
end;


function   tc()
		CloseDialog()
		TongResDialog(2)
end;


