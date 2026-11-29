--description: 长耳定光仙
--author: yichuan
--date: 2005/2/28

function main()
	if((HaveNormalItem(3,66,0,0)>=1)and(HaveNormalItem(3,67,0,0)>=1)and(HaveNormalItem(3,68,0,0)>=1)and(HaveNormalItem(3,69,0,0)>=1))then
		
			Talk(1,"no",11207)
			----获得城门NPCidx
			----打开城门
	else
			Talk(1,"no",11208)
	end;
end;

function no()
			CloseDialog()
			if((HaveNormalItem(3,66,0,0)>=1)and(HaveNormalItem(3,67,0,0)>=1)and(HaveNormalItem(3,68,0,0)>=1)and(HaveNormalItem(3,69,0,0)>=1))then
			KillNpcByIdx(DialogNpcIdx);
			DelNormalItem(3,66,0,0)
			DelNormalItem(3,67,0,0)
			DelNormalItem(3,68,0,0)
			DelNormalItem(3,69,0,0)
			end;
end;