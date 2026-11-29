function  main()

	opers = 
	{
		{"Rêi m¹ng luyÖn ®¬n","liandan";show=0},
    {"NhËn ®¬n d­îc","lingqu";show=0},
		{"B¾t ®Çu tu luyÖn","doublexp";show=0},
		{"Ng­ng tu luyÖn","tingzhi";show=0},
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
		{"Ph¸ bá §iÖn Lu©n Håi","renwu1";show=0},
	}

	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[6].show=1;
	end;
  if(GetBuildingState(DialogNpcIdx)~=0)and(IsOwnerCity()==1)then
  	opers[1].show=1;
	  if(GetNewPills()>0)then
		  opers[2].show=1;
		end;
	
		local state = GetPillsState();

		if(state==2)then
			opers[4].show=1;
			opers[3].show=0;
		else
			opers[4].show=0;
			opers[3].show=1;
		end;
  end;

	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11050)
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
function liandan()
	if(GetNewPills()==12)then
		if(GetPillsCount()<84)then
			Talk(1,"no","B¹n ®· gëi 12 viªn ®¬n d­îc ë ®iÖn Lu©n Håi, cÇn ph¶i rót mét Ýt míi cã thÓ tiÕp tôc luyÖn ®¬n.")
		else
			Talk(1,"no","§¬n d­îc trªn ng­êi cña b¹n ®· ®Çy, sè ®¬n d­îc gëi trong ®iÖn Lu©n Håi còng v­ît qu¸, kh«ng thÓ tiÕp tôc luyÖn ®¬n, h·y sö dông mét Ýt!")
		end;
	else
		StartMakePills()
		if(GetCanMakePills()>0)then
			Talk(1,"no","B¹n cã thÓ b¾t ®Çu luyÖn ®¬n, nh÷ng cÇn ph¶i rêi m¹ng míi ®­îc! Xin l­u ý mçi ngµy ®iÖn Lu©n Håi chØ cho phÐp luyÖn tèi ®a luyÖn 12 viªn!")
		else
			Talk(2,"no","Xin lçi! Mçi ngµy ®iÖn Lu©n Håi chØ cho phÐp luyÖn 12 viªn ®¬n d­îc. §¬n d­îc cña b¹n ®· luyÖn ®ñ, b¹n h·y sö dông mét Ýt. ","Yªn t©m! Ngµy mai ®iÖn Lu©n Håi sÏ gióp b¹n tiÕp tôc luyÖn ®¬n.")			
		end;
	end;
end;

function lingqu()
	local cantake = (84 - GetPillsCount())-GetNewPills();
	local take = 0
	local leave = 0
	local ndmoney=0
	if(GetPillsCount()==84)then
		Talk(1,"no","§¬n d­îc trªn ng­êi cña b¹n ®· ®ñ 84 viªn, xin sö dông bít!")
		return
	end;
	if(cantake>=0) then
		take=GetNewPills()
		leave=0
	else
		take=(84 - GetPillsCount())
		leave=GetNewPills()-(84 - GetPillsCount());
	end;
	ndmoney=10*GetLevel()*take
	if(GetCash()>=ndmoney)then
			Pay(ndmoney)
			GetAllPills();
			MsgBox("§©y lµ <color=red>"..take.."<color> viªn ®¬n d­îc, cßn d­ <color=red>"..leave.."<color> viªn, tæng céng ng­¬i ®· tèn <color=red>"..ndmoney.."<color>.","no")
	else
			MsgBox("nh­ng b¹n ph¶i tr¶ thªm <color=red>"..ndmoney.."<color> l­îng, ng­¬i ch­a ®ñ tiÒn!","no")
	end;
end;


function kaishi()
	if(GetPillsCount()>0) then
		if(HaveNormalItem(3,81,0,0)>=1)then
		MsgBox("NÕu phèi hîp thªm <color=red>Qu¶ Nh©n S©m<color> sÏ nhËn ®­îc hiÖu qu¶ cao h¬n khi luyÖn cÊp","shiyong","no")
		else
			StartUsePills(50)
			MsgBox("Lo¹i ®¬n d­îc nµy cã thÓ gióp b¹n nh©n <color=red>1.5<color> lÇn kinh nghiÖm.","no")
		end;
	else
		if(GetNewPills()>0)then
			MsgBox("B¹n kh«ng mang theo ®¬n d­îc nh­ng trong ®iÖn Lu©n Håi cßn mét Ýt, b¹n muèn lÊy ra kh«ng?","lingqu","no")
		else
			MsgBox("B¹n ®· hÕt ®¬n d­îc!","no")	
		end;
	end;
end;


function tingzhi()
	StopUsePills()
	MsgBox("Ng­¬i c¶m thÊy m×nh tiÕn bé h¬n råi ph¶i kh«ng? Cè g¾ng h¬n nhÐ!","no")
end;

function shiyong()
	if(HaveNormalItem(3,81,0,0)>=1)then
		DelNormalItem(3,81,0,0)
		StartUsePills(75)
		MsgBox("Lo¹i ®¬n d­îc nµy gióp b¹n ®¸nh qu¸i luyÖn cÊp nh©n <color=red>1.75<color> lÇn kinh nghiÖm","no")
	else
		MsgBox("Xin lçi! Ng­¬i kh«ng mang Qu¶ Nh©n S©m!","no")	
	end;
end;


function doublexp()
	local time=SystemTime()-GetTask(379)     
	if(time<7200) then
		MsgBox("B¹n trong tr¹ng th¸i <color=red>nh©n ®«i kinh nghiÖm<color>, kh«ng thÓ më chøc n¨ng nµy, ®îi l¸t quay l¹i!","no")
	else
		kaishi()
	end;
end;


