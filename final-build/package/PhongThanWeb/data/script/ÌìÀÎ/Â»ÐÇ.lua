--description: Â»ÐÇ--³äÔª±¦ÒÔ¼°Ôª±¦¶Ò»»Ê±¼ä¶Ò»»Í­Ç®
--author: yichuan
--date: 2005/1/8

function main()
	tasks=
	{
		{"LÊy Nguyªn B¶o","renwu1";show=0},
		{"§æi Nguyªn B¶o","renwu2";show=0},
		{"§æi tiÒn ®ång","renwu3";show=0},
		{"KiÓm tra Nguyªn B¶o","renwu4";show=0},
		{"TiÒn ®ång","renwu5";show=0}--------ÔÝÊ±¹Ø±ÕÍ­Ç®ÏµÍ³
	}

----ÖÁÉÙÓµÓÐÒ»¸öÔª±¦
	if(GetTreasureCount()>=1)then
				--tasks[2].show=1;
				---------------------tasks[3].show=1;						ÔÝÊ±¹Ø±ÕÍ­Ç®ÏµÍ³
	end;
	SayTask("Ta chuyªn phô tr¸ch ghi chÐp nh÷ng ®¹o ®øc hoÆc téi nghiÖt cña tam giíi",tasks)
end;

function no()
		CloseDialog()
end;

----È¡³öÔª±¦
function renwu1()
	if(IsHaveSpaceForTreasure(1)<1)then
				Talk(1,"no","Kho¶ng trèng trong r­¬ng kh«ng ®ñ.")
	elseif(GetExtPoint(2)>=1)then
				MsgBox("Muèn lÊy Nguyªn B¶o ra ­?","yes_qu","no")
	else
				Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;

function   yes_qu()
	if(GetExtPoint(2)>=1)then
				PayExtPoint(2,1)
				AddTreasure(1)
				Msg2Player("B¹n ®· lÊy ra 1 Nguyªn B¶o")
				Talk(1,"no","§· nhËn ®­îc Nguyªn B¶o. Xin h·y kiÓm tra l¹i!")
	else
				Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;

----Ôª±¦¶Ò»»Ê±¼ä
function  renwu2()
	if(GetTreasureCount()>=1)then
				tasks1=
				{
					{"§æi giê ch¬i","dian";show=1},
					{"§æi 7 ngµy ch¬i","bao";show=1}
				}
			SayTask("Kh¸ch quan muèn ®æi thêi gian ch¬i ­? Cã thÓ ®æi giê hoÆc ®æi thµnh 7 ngµy ch¬i",tasks1)
	else
			Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;

function   dian()
		MsgBox("Quý kh¸ch ®ång ý ®æi Nguyªn B¶o thµnh 25 giê ch¬i chø?","yes_dian","no")
end;

function   bao()
		MsgBox("Quý kh¸ch  ®ång ý ®æi Nguyªn B¶o thµnh 7 ngµy ch¬i chø?","yes_bao","no")
end;

function  yes_bao()
	if(GetTreasureCount()>=1)then
			WasteTreasure(1)
			UseSilver(0,1,1)
			Talk(1,"no","§æi 7 ngµy ch¬i thµnh c«ng! Xin tho¸t khái trß ch¬i sau ®ã kiÓm tra l¹i!")
	else
			Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;

function  yes_dian()
	if(GetTreasureCount()>=1)then
			WasteTreasure(1)
			UseSilver(0,0,1)
			Talk(1,"no","Sè giê ch¬i cña quý kh¸ch quan ®· ®­îc céng thªm, xin kiÓm tra l¹i.")
	else
			Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;

----Ôª±¦¶Ò»»Í­Ç®
function  renwu3()
	if(GetTreasureCount()>=1)then
			MsgBox("1 Nguyªn B¶o ®æi ®­îc 15 tiÒn ®ång","yes_tong","no")
	else
			Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;

function  yes_tong()
	if(IsHaveSpaceForCopperCash(30)<1)then
			Talk(1,"no","Kho¶ng trèng trong r­¬ng kh«ng ®ñ.")
	elseif(GetTreasureCount()>=1)then
			WasteTreasure(1)
			AddCopperCash(30)
			Talk(1,"no","§æi tiÒn ®ång thµnh c«ng! Xin kiÓm tra l¹i!")
	else
			Talk(1,"no","Tµi kho¶n cña quý kh¸ch ®ang bÞ lçi, t¹m thêi kh«ng thÓ thùc hiÖn.")
	end;
end;


function   renwu4()
----ÓµÓÐµÄÔª±¦µÄ¸öÊý
	local  i=GetExtPoint(2)
	Talk(1,"no","Quý kh¸ch hiÖn göi ë ®©y <color=green>"..i.."<color> Nguyªn B¶o.")
end;

function   renwu5()
	Talk(1,"no","1 Nguyªn B¶o ®æi ®­îc <color=green>15 tiÒn ®ång<color>. Nguyªn B¶o ®æi ra tiÒn ®ång sÏ kh«ng thÓ ®æi ng­îc l¹i.")
end;

function   no()
	CloseDialog()
end;
