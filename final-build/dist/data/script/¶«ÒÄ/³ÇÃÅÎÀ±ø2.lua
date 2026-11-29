--description:³ÇÃÅÎÀ±ø2
--author: yangfeng
--date:2005/10/23


function main()
	MsgBox("Bªn ngoµi rÊt nguy hiÓm, mau vµo bªn trong ®i! Ng­¬i muèn vµo l·nh ®Þa cña <color=red>¶i Giai Méng<color>?","yes","no")
end;

function yes()
	NewWorld(73,1614,3890);
	SetFightState(0)
	CloseDialog()
end;

function no()
		CloseDialog()
end;
