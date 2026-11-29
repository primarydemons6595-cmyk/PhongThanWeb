--description: ·âÉñÌ¨²Ö¿â
--author: yichuan
--date: 2004/5/12

function main()
         local str = GetTongName()
	 if(str~="")then
		 MsgBox("B¹n muèn gãp vµo ng©n quü l·nh ®Þa?","yes","no")
	 else
		 Talk(1,"no","B¹n ch­a gia nhËp l·nh ®Þa nµo, xin chän gia nhËp mét l·nh ®Þa")
	 end;
end;

function  yes()
		tasks = 
	{
		{"§ång thau","qingtong";show=1},
		{"TiÒn","jinqian";show=1}
	}
	
		 SayTask("Xin chän lo¹i tµi nguyªn cèng hiÕn cho l·nh ®Þa (Mçi ngµy nhËn ®­îc nhiÒu nhÊt 20 ®iÓm cèng hiÕn.)",tasks)
end;
function qingtong()
               tasks1=
       {
		{"250","renwu1";show=0},
		{"2500","renwu2";show=0}
       }
      
      if(HaveNormalItem(3,6,0,0)>=250)then
			tasks1[1].show=1
      end;
      if(HaveNormalItem(3,6,0,0)>=2500)then
			tasks1[2].show=1
      end; 
      if (HaveNormalItem(3,6,0,0)<250)then
		SayTask("§ång thau mét lÇn cèng hiÕn cho l·nh ®Þa kh«ng ®­îc Ýt h¬n <color=green>250<color>",tasks1)
      else            
		SayTask("Xin chän sè ®ång thau cèng hiÕn cho l·nh ®Þa",tasks1)
      end;
end;

function renwu1()
	 if(HaveNormalItem(3,6,0,0)>=250)then	
		 local con= GetTask(909)
		 local today=floor(SystemTime()/86400)
		 local taskday=GetTask(910)
		 if(today == taskday) then		 		      
			if  (con<20) then			  
				 MsgBox("NÕu b¹n gãp 250 ®ång thau cho l·nh ®Þa sÏ nhËn ®­îc <color=green>1 ®iÓm<color> cèng hiÕn!","yes1","no")    
			 else
				 MsgBox("Do h«m nay b¹n cèng hiÕn cho l·nh ®Þa qu¸ nhiÒu nªn lÇn nµy kh«ng nhËn ®­îc ®iÓm cèng hiÕn!","yes1","no")
                         end;
                  else
		        
                       MsgBox("NÕu b¹n gãp 250 ®ång thau cho l·nh ®Þa sÏ nhËn ®­îc <color=green>1 ®iÓm<color> cèng hiÕn!","yes1","no")
		 end;
         else
		 Talk(1,"no","§ång thau mét lÇn cèng hiÕn cho l·nh ®Þa kh«ng ®­îc Ýt h¬n <color=green>250<color>")
	end;
end;
function yes1()
 if(HaveNormalItem(3,6,0,0)>=250)then
       for i=1,250 do
		DelNormalItem(3,6,0,0)		
	end;
	 AddTongRes(1,250)
	local name=GetName()
	Msg2TongMember(name.."Gãp 250 ®ång thau cho l·nh ®Þa")
	local con= GetTask(909)
	local today=floor(SystemTime()/86400)
	local taskday=GetTask(910)
	if(today == taskday) then
		if (con<20) then
		         AddTongContri(1)		
			Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>1<color>") 
			SetTask(909,con+1)		
		else 
			 Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa!")  
			 SetTask(909,20)
		end;
	else
	         AddTongContri(1)
		SetTask(910,today)
		SetTask(909,1)
		Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>1<color>")  
        end;
 else
	Talk(1,"no","§ång thau mét lÇn cèng hiÕn cho l·nh ®Þa kh«ng ®­îc Ýt h¬n <color=green>250<color>")
 end;
end;		 

function renwu2()
	 if(HaveNormalItem(3,6,0,0)>=2500)then	
		 local con= GetTask(909)
		 local today=floor(SystemTime()/86400)
		 local taskday=GetTask(910)
		 if(today == taskday) then
		       if (con<=10)then
				MsgBox("NÕu b¹n gãp 2500 ®ång thau sÏ nhËn ®­îc <color=green>10<color> ®iÓm cèng hiÕn","yes2","no")
			elseif  (con>10)and (con<20) then
				local a=20-con
				 MsgBox("NÕu b¹n gãp 2500 ®ång thau sÏ nhËn ®­îc <color=green>"..a.."<color> ®iÓm cèng hiÕn","yes2","no")    
			 else
				 MsgBox("H«m nay b¹n cèng hiÕn cho l·nh ®Þa qu¸ nhiÒu. Dï b¹n gãp tiÕp 2500 ®ång thau còng kh«ng nhËn ®­îc ®iÓm cèng hiÕn","yes2","no")
                         end;
                 else		       
                       MsgBox("NÕu b¹n gãp 2500 ®ång thau cho l·nh ®Þa sÏ nhËn ®­îc <color=green>10 ®iÓm<color> cèng hiÕn","yes2","no")
		 end;
         else
		return renwu1()
	 end;
end;

function yes2()
 if(HaveNormalItem(3,6,0,0)>=2500)then
       for i=1,2500 do
		DelNormalItem(3,6,0,0)		
	end;
       AddTongRes(1,2500)
	local name=GetName()
	Msg2TongMember(name.."Gãp 2500 ®ång thau cho l·nh ®Þa")
	local con= GetTask(909)
	local today=floor(SystemTime()/86400)
	local taskday=GetTask(910)
	if(today == taskday) then
		 if (con<=10) then
		         AddTongContri(10)
			Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>10<color>") 
		         SetTask(909,con+10)
		 elseif(con>10)and (con<20) then
		        AddTongContri(20-con)
			Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>"..20-con.."<color>") 
			SetTask(909,20)
                  else 
		       Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa!")  
		 end;
         else  
	           AddTongContri(10)
                  SetTask(909,10)
		  SetTask(910,today)
		  Talk(1,"no","<color=green>§ång thau<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè cña l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>10<color>")
        end;
 else
	return renwu1()
 end;
end;		 

function jinqian()
               tasks2=
       {
		{"5 v¹n","renwu3";show=0},
		{"50 v¹n","renwu4";show=0},
                {"500 v¹n","renwu5";show=0}
       }
      
      if(GetCash()>=50000)then
			tasks2[1].show=1
      end;
      if(GetCash()>=500000)then
			tasks2[2].show=1
      end;
      if(GetCash()>=5000000)then
			tasks2[3].show=1
      end; 
      if (GetCash()<50000)then
		 SayTask("Mét lÇn cèng hiÕn cho l·nh ®Þa kh«ng ®­îc Ýt h¬n <color=green>5w<color>",tasks2)            
      else
		SayTask("Xin chän sè tiÒn cèng hiÕn cho l·nh ®Þa",tasks2)
     end;
end;

function renwu3()
	if(GetCash()>=50000)then
	 MsgBox("Gãp 5w sÏ kh«ng nhËn ®­îc ®iÓm cèng hiÕn cho l·nh ®Þa!","yes3","no")	  	
       else
	 Talk(1,"no","Mét lÇn cèng hiÕn cho l·nh ®Þa kh«ng ®­îc Ýt h¬n <color=green>5w<color>")
       end; 
end;

function yes3() 
  if(GetCash()>=50000)then
          Pay(50000)
          AddTongRes(0,50000)
          local name2=GetName()
	 Msg2TongMember(name2.."Gãp 5 v¹n cho l·nh ®Þa")
         Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· gãp vµo th­¬ng khè l·nh ®Þa!")
  else
	 Talk(1,"no","Mét lÇn cèng hiÕn cho l·nh ®Þa kh«ng ®­îc Ýt h¬n <color=green>5w<color>")
  end; 
end;	

function renwu4()
 
            if(GetCash()>=500000)then
		  local con= GetTask(909)
		  local today=floor(SystemTime()/86400)
		  local taskday=GetTask(910)
		  if(today == taskday) then
			if (con<20) then
				MsgBox("NÕu b¹n gãp 50 v¹n cho l·nh ®Þa sÏ nhËn ®­îc <color=green>1 ®iÓm<color> cèng hiÕn","yes4","no")    
			else
				 MsgBox("Do h«m nay b¹n cèng hiÕn cho l·nh ®Þa qu¸ nhiÒu nªn lÇn nµy kh«ng nhËn ®­îc ®iÓm cèng hiÕn!","yes4","no")
			end;
                  else		      
                       MsgBox("NÕu b¹n gãp 50 v¹n cho l·nh ®Þa sÏ nhËn ®­îc <color=green>1 ®iÓm<color> cèng hiÕn","yes4","no")
		  end;
          else
		 return renwu3()
          end;
end; 

function yes4()
   if(GetCash()>=500000)then
       		 Pay(500000)
		AddTongRes(0,500000)
		local name3=GetName()
		Msg2TongMember(name3.."Gãp 50 v¹n cho l·nh ®Þa")	
		local con= GetTask(909)
		local today=floor(SystemTime()/86400)
		local taskday=GetTask(910)
		if(today == taskday) then
			if (con<20) then
				 AddTongContri(1)
				Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>1<color>") 
				 SetTask(909,con+1)		
			else 
				Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· gãp vµo th­¬ng khè l·nh ®Þa!")  
				SetTask(909,20)
			end;
		else 
		        AddTongContri(1)
			SetTask(910,today)
			SetTask(909,1)
			Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>1<color>") 
                end;
  else
	 return renwu3()
  end;
end;		 

function renwu5()
            if(GetCash()>=5000000)then
                 local con= GetTask(909)
		 local today=floor(SystemTime()/86400)
		 local taskday=GetTask(910)
		 if(today == taskday) then
		       if (con<=10)then
				 MsgBox("NÕu b¹n gãp 500w cho l·nh ®Þa sÏ nhËn ®­îc <color=green>10 ®iÓm<color> cèng hiÕn","yes5","no")
			elseif  (con>10)and (con<20) then
				local a=20-con
				 MsgBox("NÕu b¹n gãp 500 v¹n, ®Óm cèng hiÕn nhËn ®­îc lµ <color=green>"..a.."<color> ®iÓm cèng hiÕn","yes5","no")    
			 else
				MsgBox("Do h«m nay b¹n gãp qu¸ nhiÒu tµi nguyªn cho l·nh ®Þa, nÕu gãp tiÕp 500w sÏ kh«ng nhËn ®­îc ®iÓm cèng hiÕn","yes5","no")
                         end;
                 else 
		      
                       MsgBox("NÕu b¹n gãp 500w cho l·nh ®Þa sÏ nhËn ®­îc <color=green>10 ®iÓm<color> cèng hiÕn","yes5","no")
		 end;
         else
		return renwu4()
	 end;
end;

function yes5()
 if(GetCash()>=5000000)then              
           Pay(5000000)
	 AddTongRes(0,5000000)
	local name=GetName()
	Msg2TongMember(name.."Gãp 500w cho l·nh ®Þa")
	local con= GetTask(909)
	local today=floor(SystemTime()/86400)
	local taskday=GetTask(910)
	if(today == taskday) then
		if (con<=10) then
		        AddTongContri(10)
			Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>10<color>") 
		         SetTask(909,con+10)
		 elseif(con>10)and (con<20) then
		         AddTongContri(20-con)
			Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>"..20-con.."<color>") 
			SetTask(909,20)
                  else 
		       Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· gãp vµo th­¬ng khè l·nh ®Þa!") 
		 end;
	 else
	            AddTongContri(10)
                   SetTask(909,10)
		   SetTask(910,today)
		   Talk(1,"no","<color=green>TiÒn<color> cña b¹n ®· ®­îc gãp vµo th­¬ng khè l·nh ®Þa, ®iÓm cèng hiÕn t¨ng <color=green>10<color>") 
	  end;
  else
		return renwu4()
  end;
end; 

function no()
		CloseDialog()
end;