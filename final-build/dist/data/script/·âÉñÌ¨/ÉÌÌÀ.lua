--description: ÉÌÌÀ
--author: yichuan
--date: 2004/6/10

function main(sel)
	tasks = 
	{
		{"LËp thµnh","renwu1";show=0}
	}
			if(HaveNormalItem(3,58,0,0)>=1)and(HaveNormalItem(3,59,0,0)>=1)and(HaveNormalItem(3,60,0,0)>=1)and(HaveNormalItem(3,61,0,0)>=1)and(IsTongMember()==1)then
					tasks[1].show=1;
			end;
			SayTask(10297,tasks)
end;

function  renwu1()
		if(GetCityCount()>=25)then
				Talk(1,"no",10298)
		elseif(IsCreateCity()==1)then
				Talk(1,"no",10299)	
		elseif(IsCreateCityRight()~=1)then
				Talk(1,"no",10300)
		elseif(GetTongGlory()<800)then
				Talk(1,"no",11190)
		elseif(GetCredit()>=5000)then
				CloseDialog()
				CreateCityDialog()
		else
				Talk(1,"no",10301)			
		end;
end;

function no()
		CloseDialog()
end;
