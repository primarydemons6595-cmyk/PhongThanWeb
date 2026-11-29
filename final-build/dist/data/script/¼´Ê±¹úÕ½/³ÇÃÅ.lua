function  main()

	opers = 
	{
		{"Më cæng thµnh","renwu1";show=0},
		{"§ãng cæng thµnh","renwu2";show=0},
		{"ThuyÕt minh kiÕn tróc","sm";show=0}
	}
	if(IsOwnerCity()==1)then
			opers[1].show=1;
			opers[2].show=1;
	end;

	DialogNpcIdx=GetCityGateNpcIdx()
	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11041)
end;

function  renwu1()
		SetBarrierState(GetCityGateNpcIdx(),0)
		CloseDialog()
end;

function  renwu2()
		SetBarrierState(GetCityGateNpcIdx(),1)
		CloseDialog()
end;

function  no()
		CloseDialog()
end;
