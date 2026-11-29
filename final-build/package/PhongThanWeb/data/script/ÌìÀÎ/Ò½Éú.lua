--description: 药店-药品销售商
--author: yichuan
--date: 2004/6/10

function main(sel)
		tasks = 
		{
		 {"Dc ph萴","renwu1";show=1},
		 {"Chi課 u","renwu2";show=1}
		}
	SayTask("V飊g n祔 y r蓎 hi觤 nguy, ngi n猲 mua m閠 輙 dc ph萴  ph遪g th﹏!",tasks)
end;

function renwu1()
		CloseDialog()
		Sale(16);
end;

function renwu2()
		CloseDialog()
		SetFightState(1);
end;

function no()
		CloseDialog()
end;
