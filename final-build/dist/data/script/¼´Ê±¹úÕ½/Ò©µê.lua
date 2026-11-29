--description: “©µÍ-“©∆∑œ˙ €…Ã
--author: yichuan
--date: 2004/6/10

function main(sel)
	opers = 
	{
		{"D≠Óc ph»m","renwu2";show=0},
		{"Thuy’t minh ki’n trÛc","sm";show=0},
		{"Ph∏ b· D≠Óc Æi’m","renwu1";show=0},
	}
	if(GetBuildingState(DialogNpcIdx)~=0)then
			opers[1].show=1;
	end;
	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[3].show=1;
	end;

	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11045)
end;

function  renwu1()
		MsgBox(10861,"chai","no")
end;

function  chai()
		DestroyBuilding(DialogNpcIdx)
		CloseDialog()
end;

function renwu2()
		CloseDialog()
		Sale(1);
end;

function no()
		CloseDialog()
end;
