--description:ÍÀ·ò
--author: liumingda
--date:2005/11/03


function main()
	local tasks = 
		{
		 {"Tïy tôc","taojiao";show=0},
		}
	local t1=(GetBit(GetTask(612),8))
	local t2=(GetBit(GetTask(612),9))
	local t3=(GetBit(GetTask(612),10))
	local t4=(GetBit(GetTask(612),11))
	local membercount=GetTeamSize()
	local oldPlayer=PlayerIndex
	local str=""
	if	    t1==1 
		and t2==1 
		and t3==0 
		and t4==0 
		and (GetMorphType()==505) 
		then
		tasks[1].show=1
		str="<color=green>§å tÓ<color>: Di téc ta tõ ®êi tæ ®Õn nay sèng ë ®©y, dï yªu thó hoµnh hµnh còng kh«ng thÓ bá n¬i nµy ®­îc. Nh­ng gÇn ®©y..."
	elseif      t1==0 
		and t2==0 
		and t3==1 
		and t4==0 
		then
		str="<color=green>§å tÓ<color>: Trong L­u Ba s¬n cã nhiÒu hå, trong ®ã cã mét hå chİnh gi÷a cã 2 Th¹ch trô, cã thÓ ®Õn t×m ng­êi hái xem."
		Msg2Player("Trong L­u Ba s¬n cã nhiÒu hå, trong ®ã cã mét hå chİnh gi÷a cã 2 Th¹ch trô, cã thÓ ®Õn t×m ng­êi hái xem. ")
	else 
		str="<color=green>§å tÓ<color>: Di téc ta tõ ®êi tæ ®Õn nay sèng ë ®©y, dï yªu thó hoµnh hµnh còng kh«ng thÓ bá n¬i nµy ®­îc. Nh­ng gÇn ®©y..."
	end;
	SayTask(str,tasks)
end;

function taojiao()
	Talk(1,"huida","ChØ tiÕc c¸i g×?")
end;

function huida()
	Talk(1,"taojiao2","<color=green>§å tÓ<color>: Ng­¬i muèn häc lµm b¸nh sñi c¶o ë vïng nµy ­? Trõ khi tuyÕt r¬i vµo mïa hÌ!")
end;

function taojiao2()
	Talk(1,"huida2","§óng vËy! Chóng t«i ®­îc YÓn Vò c« n­¬ng nhê ®Õn l·nh gi¸o ph­¬ng ph¸p lµm sñi c¶o.")
end;

function huida2()
	Talk(1,"taskjudge","<color=green>§å tÓ<color>: Ta kh«ng biÕt! Trong L­u Ba s¬n cã 2 c©y Th¹ch trô, cã thÓ vµo ®ã t×m ng­êi hái xem. (<color=green>tr­íc khi biÕn th©n phï mÊt t¸c dông cÇn ®Õn chç NPC ®Ó bæ sung<color>) ")
end;

function taskjudge()
	local membercount=GetTeamSize()
	local t1=(GetBit(GetTask(612),8))
	local t2=(GetBit(GetTask(612),9))
	local t3=(GetBit(GetTask(612),10))
	local t4=(GetBit(GetTask(612),11))
	local count=0; --¼ÇÂ¼¶ÓÎéÖĞÓĞ×Ê¸ñ¼ÌĞøÈÎÎñµÄÈËÊı
	if membercount==3 then
		if	    t1==1 
			and t2==1 
			and t3==0 
			and t4==0 
			and membercount==3 
		then
			local oldPlayer=PlayerIndex
			for i=1,membercount do
				PlayerIndex=GetTeamMember(i)
				local t1=(GetBit(GetTask(612),8))
				local t2=(GetBit(GetTask(612),9))
				local t3=(GetBit(GetTask(612),10))
				local t4=(GetBit(GetTask(612),11))
				if	    t1==1 
					and t2==1
					and t3==0 
					and t4==0
				then
					count=count+1
				end
			end;
			PlayerIndex=oldPlayer
		end;
		if(count==membercount)then
			rangejudge()
		else			
			Talk(1,"no","<color=red>NhiÖm vô cña thµnh viªn trong nhãm kh«ng gièng nhau, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı tr­íc råi nhËn l¹i nhiÖm vô<color>")
			local oldPlayer=PlayerIndex
			for i=1,membercount do
				PlayerIndex=GetTeamMember(i)
				Msg2Player("NhiÖm vô cña thµnh viªn trong nhãm kh«ng gièng nhau, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı tr­íc råi nhËn l¹i nhiÖm vô")
				TopMessage("NhiÖm vô cña thµnh viªn trong nhãm kh«ng gièng nhau")
			end;
			PlayerIndex=oldPlayer
		end;
	else			
			Talk(1,"no","<color=red>thµnh viªn trong nhãm kh«ng ®ñ 3 ng­êi, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı råi h·y nhËn l¹i nhiÖm vô <color>")
			local oldPlayer=PlayerIndex
			for i=1,membercount do
				PlayerIndex=GetTeamMember(i)
				Msg2Player("Thµnh viªn trong nhãm kh«ng ®ñ ng­êi, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı tr­íc sau ®ã nhËn l¹i nhiÖm vô ")
				TopMessage("Thµnh viªn trong nhãm kh«ng ®ñ 3 ng­êi")
			end;
			PlayerIndex=oldPlayer
	end;
end;

function rangejudge()
	local membercount=GetTeamSize()
	local rangecount=0; --¼ÇÂ¼¶ÓÎéÖĞÔÚÒ»¶¨¾àÀë·¶Î§ÒÔÄÚµÄÈËÊı
	if (membercount==3) then
		local oldPlayer=PlayerIndex
		local m1,x1,y1=GetWorldPos()
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			local m2,x2,y2=GetWorldPos()
			if((m1==m2)and((x1-x2)*(x1-x2)+(y1-y2)*(y1-y2))<20*20) then
				rangecount=rangecount+1
			end;
		end;
		PlayerIndex=oldPlayer
		if rangecount==membercount then
			teamjudge()
		else
			Talk(1,"no","<color=red>cù ly cña thµnh viªn trong nhãm qu¸ xa, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı tr­íc sau ®ã nhËn l¹i nhiÖm vô <color>")
			local oldPlayer=PlayerIndex
			for i=1,membercount do
				PlayerIndex=GetTeamMember(i)
				Msg2Player("Cù ly cña thµnh viªn trong nhãm qu¸ xa, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı tr­íc sau ®ã nhËn l¹i nhiÖm vô ")
				TopMessage("Trong nhãm cã thµnh viªn kho¶ng c¸ch qu¸ xa")
			end;
			PlayerIndex=oldPlayer
		end;
	
	end;
end;

function teamjudge()
	local membercount=GetTeamSize()
	local oldPlayer=PlayerIndex
	local id1=GetTask(608)
	local id2=GetTask(609)
	local id3=GetTask(610)
	local judgecount=0;
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			local nameid=GetNameID()
			if(nameid==id1 or nameid==id2 or nameid==id3)then
				judgecount=judgecount+1
			end
			PlayerIndex=oldPlayer
		end
	if judgecount==3 then
		buff()
	else
		Talk(1,"no","<color=red>Trong nhãm cã thµnh viªn kh«ng ®óng nh­ lóc ®Çu, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı råi nhËn l¹i nhiÖm vô<color>")
		local oldPlayer=PlayerIndex
		for i=1,membercount do
			PlayerIndex=GetTeamMember(i)
			Msg2Player("Trong nhãm cã thµnh viªn kh«ng ®óng nh­ lóc ®Çu, kh«ng thÓ tiÕp tôc nhiÖm vô, xin xö lı råi nhËn l¹i nhiÖm vô")
			TopMessage("Trong nhãm cã thµnh viªn kh«ng phï hîp ®iÒu kiÖn")
		end;
		PlayerIndex=oldPlayer
	end
end;

function buff()
	local membercount=GetTeamSize()
	local oldPlayer=PlayerIndex
	for i=1,membercount do
		PlayerIndex=GetTeamMember(i)
		--local job=GetPlayerType()+1
		--local l=120 - GetLevel()
		--local adj={{4,9,3,0},{3,6,2,0},{3,7,4,0}}	--¼×Ê¿¡¢µÀÊ¿¡¢ÒìÈË
		--ClearAllEnhance()
		--Enhance(179, 300, l*adj[job][1], l*adj[job][1])		--·ÀÓù
		--Enhance(86, 300, l*adj[job][2], l*adj[job][2])		--ÑªÁ¿
		--Enhance(151, 300, l*adj[job][3], l*adj[job][3])		--ÉÁ±Ü
			--Enhance(Type, 300, l*adj[job][4], l*adj[job][4])	
		--TopMessage("ÄãÒÑ»ñµÃÁË5·ÖÖÓÁÙÊ±ÄÜÁ¦ÔöÇ¿")
		--------------------------------------ÁìÈ¡BUFF
	
		if (GetBit(GetTask(612),4))==0    --¼ì²âÊÇ·ñÒÑÁì¾­Ñé½±Àø
			then
			local exp=GetNextExp()-GetExp()
				if(exp>=50000)then
				AddOwnExp(50000) --¾­Ñé½±Àø
			else
				AddOwnExp(exp) 
				AddOwnExp(50000-exp)
			end;
			Msg2Player("B¹n nhËn ®­îc 50000 ®iÓm kinh nghiÖm")
			TopMessage("B¹n nhËn ®­îc 50000 ®iÓm kinh nghiÖm")
			--AddNormalItem(6,0,171,0,0,0)  --Ì«ÇåÓñ¾§µ¤(Ãü)
			--AddNormalItem(6,0,172,0,0,0)  --Ì«ÇåĞş»Æµ¤(·À)
			--Msg2Player("Äã»ñµÃÁËÒ»Ğ©¶«ÒÄÃÜÒ©")
			--TopMessage("Äã»ñµÃÁËÒ»Ğ©¶«ÒÄÃÜÒ©")
		end;		
		PolyMorph(-1,0,0,0,0)
		SetTask(612,SetBit(GetTask(612),4,1))  --´ËĞĞ±íÊ¾µ±Ç°ÈÎÎñÊÇ·ñÒÑÁìÈ¡½±Àø
		SetTask(612,SetBit(GetTask(612),8,0))  --ÒÔÏÂ4ĞĞÒÔ2½øÖÆ±íÊ¾ÈÎÎñ½ø¶È×´Ì¬
		SetTask(612,SetBit(GetTask(612),9,0))
		SetTask(612,SetBit(GetTask(612),10,1))
		SetTask(612,SetBit(GetTask(612),11,0))
		TopMessage("Hoµn thµnh b­íc nhiÖm vô nµy")
		Msg2Player("B¹n nhËn ®­îc sù hç trî cña BiÕn th©n phï trong 4 phót, h·y tËn dông thêi gian!")
		Talk(1,"no","<color=green>§å tÓ<color>: Trong L­u Ba s¬n cã nhiÒu hå, trong ®ã cã mét hå chİnh gi÷a cã 2 Th¹ch trô, cã thÓ ®Õn t×m ng­êi hái xem.")
		Msg2Player("Trong L­u Ba s¬n cã nhiÒu hå, trong ®ã cã mét hå chİnh gi÷a cã 2 Th¹ch trô, cã thÓ ®Õn t×m ng­êi hái xem. ")
		PolyMorph(419,0,2,12,240)   -- ¿¹ÆìÊ¿±ø=¡£=
	end;
	local bingo=random(1,29999)
	PlayerIndex=GetTeamMember(floor(bingo/10000)+1)
	PolyMorph(505,0,2,12,240)
	PlayerIndex=oldPlayer
end;


function no()
		CloseDialog()
end;
