--description: ÈÎÎñÎïÆ·ÏúÊÛ
--author: yichuan
--date: 2004/6/10

function main(sel)
	Talk(2,"next",10445,10446)
end;

function next()
	Talk(1,"shoucang",10447)
end;


function shoucang()
	tasks = 
	{
		{"VËt phÈm n/v chñ tuyÕn","renwu1";show=1},
		{"VËt phÈm n/v §«ng Di","renwu2";show=1}
	}
	SayTask(10448,tasks)
end;

function  renwu1()
		if(GetCredit()>=50)then
			Say(10628,38,"Th­ tiÕn cö/v1","ThÇn Oanh/v2","Th¹ch tö/v3","An c­ ®å/v4","HuyÕt th­/v7","Gç trÇm h­¬ng/v8","Ên tÝn/v9","R©u ThÇn long/v10","ThiÕp mêi/v12","Canh tØnh r­îu/v13","Dòng sÜ giíi chØ/v14","Kim Hµ Qu¸n/v15","Ma huyÕt/v16","Phong ThÇn B¶ng/v20","Háa th¹ch/v21","Dòng §ao/v22","Cuèc/v23","Hép gÊm/v24","ThÇn KhÝ/v25","M¶nh ThÇn KhÝ/v26","Thiªn Lý Nh·n/v27","Thøc ¨n cña dÞ nh©n/v28","Tö Kim hå l«/v29","Hå l« Linh hån/v30","§Þnh H¶i b¶o ch©u/v31","m¶nh L­u Tinh/v32","Cá Huyªn/v33","LiÔu Méc/v34","Phong Ên Linh Ph­ín/v35","B¸ch Linh ph­ín/v36","Tróc Gi¶n/v37","ThÇn Dô kÝnh/v38","Chóc Ng­ huyÕt/v39","Thè Ng­ huyÕt/v40","ThÓ Ng­ huyÕt/v41","C«n L«n kÝnh/v42","Khø lai phï/v43","Bá qua/no")
		else
			Talk(1,"no",10627)
		end;
end;

function  renwu2()
		if(GetCredit()>=50)then
			Say(10628,9,"Binh phï/v44","Th«ng hµnh lÖnh/v45","Th­ cña §Æng Cöu C«ng/v46","Th­ cña YÓn B¸ Ých/v47","Hé Th©n Linh Phï/v48","Tiªn Th¶o Lé/v49","Hoµn Linh §¬n/v50","Di Tiªn t¸n/v51","Bá qua/no")
		else
			Talk(1,"no",10627)
		end;
end;

function  v42()
		DecCredit(50)
		AddEventItem(40)
		CloseDialog()
end;

function  v1()
		DecCredit(50)
		AddEventItem(0)
		CloseDialog()
end;

function  v2()
		DecCredit(50)
		AddEventItem(1)
		CloseDialog()
end;

function  v3()
		DecCredit(50)
		AddEventItem(2)
		CloseDialog()
end;

function  v4()
		DecCredit(50)
		AddEventItem(3)
		CloseDialog()
end;

function  v5()
		DecCredit(50)
		AddEventItem(4)
		CloseDialog()
end;

function  v6()
		DecCredit(50)
		AddEventItem(5)
		CloseDialog()
end;

function  v7()
		DecCredit(50)
		AddEventItem(11)
		CloseDialog()
end;

function  v8()
		DecCredit(50)
		AddEventItem(45)
		CloseDialog()
end;

function  v9()
		DecCredit(50)
		AddEventItem(12)
		CloseDialog()
end;

function  v10()
		DecCredit(50)
		AddEventItem(13)
		CloseDialog()
end;

function  v11()
		DecCredit(50)
		AddEventItem(14)
		CloseDialog()
end;

function  v12()
		DecCredit(50)
		AddEventItem(15)
		CloseDialog()
end;

function  v13()
		DecCredit(50)
		AddEventItem(16)
		CloseDialog()
end;

function  v14()
		DecCredit(50)
		AddEventItem(17)
		CloseDialog()
end;

function  v15()
		DecCredit(50)
		AddEventItem(18)
		CloseDialog()
end;

function  v16()
		DecCredit(50)
		AddEventItem(19)
		CloseDialog()
end;

function  v17()
		DecCredit(50)
		AddEventItem(6)
		CloseDialog()
end;

function  v18()
		DecCredit(50)
		AddEventItem(7)
		CloseDialog()
end;

function  v19()
		DecCredit(50)
		AddEventItem(8)
		CloseDialog()
end;

function  v20()
		DecCredit(50)
		AddEventItem(9)
		CloseDialog()
end;

function  v21()
		DecCredit(50)
		AddEventItem(20)
		CloseDialog()
end;

function  v22()
		DecCredit(50)
		AddEventItem(24)
				CloseDialog()
end;

function  v23()
		DecCredit(50)
		AddEventItem(25)
		CloseDialog()
end;

function  v24()
		DecCredit(50)
		AddEventItem(26)
		CloseDialog()
end;

function  v25()
		DecCredit(50)
		AddEventItem(27)
		CloseDialog()
end;

function  v26()
		DecCredit(50)
		AddEventItem(28)
		CloseDialog()
end;

function  v27()
		DecCredit(50)
		AddEventItem(29)
		CloseDialog()
end;

function  v28()
		DecCredit(50)
		AddEventItem(30)
		CloseDialog()
end;

function  v29()
		DecCredit(50)
		AddEventItem(31)
		CloseDialog()
end;

function  v30()
		DecCredit(50)
		AddEventItem(32)
		CloseDialog()
end;

function  v31()
		DecCredit(50)
		AddEventItem(33)
		CloseDialog()
end;

function  v32()
		DecCredit(50)
		AddEventItem(37)
				CloseDialog()
end;

function  v33()
		DecCredit(50)
		AddEventItem(38)
		CloseDialog()
end;

function  v34()
		DecCredit(50)
		AddEventItem(39)
				CloseDialog()
end;

function  v35()
		DecCredit(50)
		AddEventItem(42)
		CloseDialog()
end;

function  v36()
		DecCredit(50)
		AddEventItem(43)
		CloseDialog()
end;

function  v37()
		DecCredit(50)
		AddEventItem(10)
		CloseDialog()
end;

function  v38()
		DecCredit(50)
		AddEventItem(4)
		CloseDialog()
end;

function  v39()
		DecCredit(50)
		AddEventItem(34)
		CloseDialog()
end;

function  v40()
		DecCredit(50)
		AddEventItem(35)
		CloseDialog()
end;

function  v41()
		DecCredit(50)
		AddEventItem(36)
		CloseDialog()
end;


function  v43()
		DecCredit(50)
		AddNormalItem(6,1,34,1,0,0)
		CloseDialog()
end;

function  v44()
		DecCredit(50)
		AddEventItem(106)
		CloseDialog()
end;

function  v45()
		DecCredit(50)
		AddEventItem(107)
		CloseDialog()
end;

function  v46()
		DecCredit(50)
		AddEventItem(110)
		CloseDialog()
end;

function  v47()
		DecCredit(50)
		AddEventItem(109)
		CloseDialog()
end;

function  v48()
		DecCredit(50)
		AddEventItem(108)
		CloseDialog()
end;

function  v49()
		DecCredit(50)
		AddEventItem(111)
		CloseDialog()
end;

function  v50()
		DecCredit(50)
		AddEventItem(112)
		CloseDialog()
end;

function  v51()
		DecCredit(50)
		AddEventItem(113)
		CloseDialog()
end;

function  no()
		CloseDialog()
end;
