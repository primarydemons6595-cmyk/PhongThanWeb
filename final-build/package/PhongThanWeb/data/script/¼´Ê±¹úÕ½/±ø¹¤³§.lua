function  main()

	opers = 
	{
		{"Thuy’t minh ki’n trÛc","sm";show=0},
		{"Ph∏ b· Phﬂng chi’n xa","renwu1";show=0},
	}
	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[2].show=1;
	end;

	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11046)
end;

function  renwu1()
		MsgBox(10861,"chai","no")
end;

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end;

function  no()
		CloseDialog()
end;
