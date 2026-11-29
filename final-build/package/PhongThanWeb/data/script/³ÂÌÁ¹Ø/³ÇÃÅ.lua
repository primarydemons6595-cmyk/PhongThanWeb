--author: yujin
--date:2004/5/11

function main()
	tasks = 
	{
		{"Më cæng trêi","renwu";show=0}
	}
	if(GetLevel()>=60)then
			tasks[1].show=1;
			----»ñµÃ³ÇÃÅNPCidx
			----´ò¿ª³ÇÃÅ
	end;
		SayTask("Ng­¬i muèn qua ®©y cÇn ph¶i ®¹t cÊp 60, nép <color=green>100 v¹n vµ Hång B¶o th¹ch, Lam B¶o th¹ch mçi thø 5 viªn<color>. Nh­ng ",tasks)
end;

function no()
			CloseDialog()
end;

function renwu()
			if((GetCash()>=1000000)and(HaveNormalItem(3,41,0,0)>=5)and(HaveNormalItem(3,79,0,0)>=5))then
				KillNpcByIdx(DialogNpcIdx);
				Pay(1000000)
				DelNormalItem(3,41,0,0)
				DelNormalItem(3,41,0,0)
				DelNormalItem(3,41,0,0)
				DelNormalItem(3,41,0,0)
				DelNormalItem(3,41,0,0)
				DelNormalItem(3,79,0,0)
				DelNormalItem(3,79,0,0)
				DelNormalItem(3,79,0,0)
				DelNormalItem(3,79,0,0)
				DelNormalItem(3,79,0,0)
				CloseDialog()
			else
				Talk(1,"no","VËt phÈm hoÆc tiÒn c¶u ng­¬i cßn thiÕu!")
			end;
end;
