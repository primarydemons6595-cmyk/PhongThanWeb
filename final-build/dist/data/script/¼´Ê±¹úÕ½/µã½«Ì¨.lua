function  main()

	opers = 
	{
		{"ThuyÕt minh kiÕn tróc","sm";show=0},
  	{"Hoµng Kim ","duihuan";show=0},
		{"Ph¸ bá T­íng ®µi","renwu1";show=0},
	}
	if(IsHaveTongRight(11)==1)and(IsOwnerCity()==1)then
			opers[3].show=1;
	end;
	if(GetBuildingState(DialogNpcIdx)~=0)and(IsOwnerCity()==1)then
	    opers[2].show=1;
  end;
	BuildingOperator("",opers)
end;

function   sm()
		Talk(1,"no",11054)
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
function  duihuan()
         opers1 =
         {
             {"Ngäc tû","renwu2";show=1},
	     {"S¸ch ch­ hÇu","renwu3";show=1}
         }
    
        BuildingOperator("",opers1)   
end;
function renwu2()
            if (HaveNormalItem(3,83,0,0)>=1) then 
            MsgBox("<color=green>1 Ngäc tû<color> cã thÓ ®æi <color=green>1 Hoµng Kim<color>, ®ång thêi ®é cèng hiÕn t¨ng 1","yes","no")
            else
            Talk (1,"no","B¹n kh«ng mang <color=green>Ngäc tû<color> ®Ó ®æi <color=green>Hoµng Kim<color>")
            end;
end;
function yes()
	    if (HaveNormalItem(3,83,0,0)>=1) then 
	    	DelNormalItem(3,83,0,0)
           	AddCityIndexRes(4,1)
            AddTongContri(1)
            Talk(1,"no","<color=green>Ngäc tû<color> cña b¹n ®· ®æi thµnh <color=green>Hoµng Kim<color>, ®é cèng hiÕn l·nh ®Þa t¨ng 1")
           	Msg2TongMember(GetName().."Gãp 1 Ngäc tû, Hoµng Kim cña l·nh ®Þa t¨ng 1")
       else
            Talk (1,"no","B¹n kh«ng mang <color=green>Ngäc tû<color> ®Ó ®æi <color=green>Hoµng Kim<color>")
	end;
end;

function renwu3()
          if (HaveNormalItem(3,58,0,0)>=1) or(HaveNormalItem(3,59,0,0)>=1) or(HaveNormalItem(3,60,0,0)>=1) or(HaveNormalItem(3,61,0,0)>=1) then
            MsgBox("<color=green>1 quyÓn s¸ch ch­ hÇu<color> cã thÓ ®æi <color=green>2 Hoµng Kim l·nh ®Þa<color> ®ång thêi ®é cèng hiÕn t¨ng 1","yes1","no")
          else
            Talk (1,"no","B¹n kh«ng mang <color=green>s¸ch ch­ hÇu<color> ®Ó ®æi <color=green>Hoµng Kim<color>")
          end;
end;
function yes1()
        if (HaveNormalItem(3,58,0,0)>=1) then
			DelNormalItem(3,58,0,0)
			AddCityIndexRes(4,2)
			AddTongContri(1)
			Talk(1,"no","<color=green>S¸ch ch­ hÇu<color> cña b¹n ®· ®æi thµnh <color=green>Hoµng Kim<color>, ®é cèng hiÕn l·nh ®Þa t¨ng 1")
			Msg2TongMember(GetName().."Gãp 1 quyÓn s¸ch ch­ hÇu, l·nh ®Þa t¨ng 2 Hoµng Kim")
        elseif (HaveNormalItem(3,59,0,0)>=1) then
            DelNormalItem(3,59,0,0)
            AddCityIndexRes(4,2)
            AddTongContri(1)
            Talk(1,"no","<color=green>S¸ch ch­ hÇu<color> cña b¹n ®· ®æi thµnh <color=green>Hoµng Kim<color>, ®é cèng hiÕn l·nh ®Þa t¨ng 1")
            Msg2TongMember(GetName().."Gãp 1 quyÓn s¸ch ch­ hÇu, l·nh ®Þa t¨ng 2 Hoµng Kim")
	    elseif (HaveNormalItem(3,60,0,0)>=1) then
            DelNormalItem(3,60,0,0)
            AddCityIndexRes(4,2)
            AddTongContri(1)
            Talk(1,"no","<color=green>S¸ch ch­ hÇu<color> cña b¹n ®· ®æi thµnh <color=green>Hoµng Kim<color>, ®é cèng hiÕn l·nh ®Þa t¨ng 1")
            Msg2TongMember(GetName().."Gãp 1 quyÓn s¸ch ch­ hÇu, l·nh ®Þa t¨ng 2 Hoµng Kim")
        elseif (HaveNormalItem(3,61,0,0)>=1) then
            DelNormalItem(3,61,0,0)
            AddCityIndexRes(4,2)
            AddTongContri(1)
            Talk(1,"no","<color=green>S¸ch ch­ hÇu<color> cña b¹n ®· ®æi thµnh <color=green>Hoµng Kim<color>, ®é cèng hiÕn l·nh ®Þa t¨ng 1")
            Msg2TongMember(GetName().."Gãp 1 quyÓn s¸ch ch­ hÇu, l·nh ®Þa t¨ng 2 Hoµng Kim")
		else
			Talk (1,"no","B¹n kh«ng mang <color=green>s¸ch ch­ hÇu<color> ®Ó ®æi <color=green>Hoµng Kim<color>")
        end;       
end;



