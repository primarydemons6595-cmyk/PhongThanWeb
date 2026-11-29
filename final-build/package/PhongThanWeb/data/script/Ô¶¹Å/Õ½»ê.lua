function main()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then 
		local tasks =
		{
			{"L­ h­¬ng","lu";show=1},
			{"Bïa trõ tµ","fu";show=1},
			{"KiÕm gç","jian";show=1}, 
			{"Chuéc Hån ®¨ng","deng";show=1}
		}
		SayTask("§¹i chiÕn ThÇn Ma lÇn tr­íc lµ mét trËn hµo kiÕp, chóng ta lµ nh÷ng ng­êi bÊt h¹nh trë thµnh vËt hy sinh! §¸ng hËn!",tasks)
	else
		Msg2Player("ChØ cã B¸ Gi¸m ë Phong ThÇn ®µi cã thÓ siªu ®é ®­îc chiÕn hån!")
		TopMessage("Trong lßng ChiÕn Hån chøa ®Çy thï hËn, hy väng ta cã thÓ siªu ®é nã")
	end	
end;

function lu()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		MsgBox("TÕ tæ cÇn <color=green>1 l­ h­¬ng<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 Hoµng töu<color>. §· ®ñ ch­a?","luover","no")
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end

function luover()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		if (HaveNormalItem(3,94,0,0)>=1) and (HaveNormalItem(3,97,0,0)>=1) and (HaveNormalItem(3,98,0,0)>=1) then
			DelNormalItem(3,94,0,0)
			DelNormalItem(3,97,0,0) 
			DelNormalItem(3,98,0,0)
			local   i=random(1,100)
 
			if (i<=80) then
				i=5
			else
				i=0
			end
			SetTask(823,GetTask(823)+i)
 
			SetTask(822,GetTask(822)+1)
			if (GetTask(822)>=2) and (GetTask(822)<=5)  then
				if (i>0) then
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. ","no")
				else 
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ kh«ng thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. ","no")
				end
			elseif (GetTask(822)>=6) then
				SetTask(822,0)
				local j=GetTask(823) 
				if (j>=20) then 
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddNormalItem(3,86,0,0,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					end
				elseif (j>=15) and (j<=19) then
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddIBBuff(200)		
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					end
				else 
					AddNormalItem(6,1,178,1,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					end
				end
				SetTask(823,0)
			end
		else
			MsgBox("TÕ tæ cÇn <color=green>1 l­ h­¬ng<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Ng­¬i mau chuÈn bŞ kÎo qua giê lµnh.. ","no")
		end
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end

function fu()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		MsgBox("TÕ tæ cÇn <color=green>1 Chu Tµ phï<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Cã ®ñ ch­a?","fuover","no")
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end

function fuover()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		if (HaveNormalItem(3,96,0,0)>=1) and (HaveNormalItem(3,97,0,0)>=1) and (HaveNormalItem(3,98,0,0)>=1) then
			DelNormalItem(3,96,0,0)
			DelNormalItem(3,97,0,0) 
			DelNormalItem(3,98,0,0)
			local   i=random(1,100) 
			if (i<=75) then
				i=random(4,6)
 
			else
				i=0
			end
			SetTask(823,GetTask(823)+i) 
			SetTask(822,GetTask(822)+1)
			if (GetTask(822)>=2) and (GetTask(822)<=5)  then
				if (i>0) then
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. ","no")
				else 
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ kh«ng thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. ","no")
				end
			elseif (GetTask(822)>=6) then
				SetTask(822,0)
				local j=GetTask(823) 
				if (j>=20) then 
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddNormalItem(3,86,0,0,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					end
				elseif (j>=15) and (j<=19) then
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddIBBuff(200)		
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					end
				else 
					AddNormalItem(6,1,178,1,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					end
				end
				SetTask(823,0)
			end
		else
			MsgBox("TÕ tæ cÇn <color=green>1 Chu Tµ phï<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Ng­¬i mau chuÈn bŞ kÎo qua giê lµnh.. ","no")
		end
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end

function jian()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		MsgBox("TÕ tæ cÇn <color=green>1 §µn Méc kiÕm<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Cã ®ñ ch­a?","jianover","no")
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end

function jianover()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		if (HaveNormalItem(3,95,0,0)>=1) and (HaveNormalItem(3,97,0,0)>=1) and (HaveNormalItem(3,98,0,0)>=1) then
			DelNormalItem(3,95,0,0)
			DelNormalItem(3,97,0,0) 
			DelNormalItem(3,98,0,0)
			local   i=random(1,100) 
			if (i<=70) then
				i=random(3,7) 
			else
				i=0
			end
			SetTask(823,GetTask(823)+i) 
			SetTask(822,GetTask(822)+1)
			if (GetTask(822)>=2) and (GetTask(822)<=5)  then
				if (i>0) then
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. ","no")
				else 
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ kh«ng thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. ","no")
				end
			elseif (GetTask(822)>=6) then
				SetTask(822,0)
				local j=GetTask(823) 
				if (j>=20) then 
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddNormalItem(3,86,0,0,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					end
				elseif (j>=15) and (j<=19) then
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddIBBuff(200)		
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					end
				else 
					AddNormalItem(6,1,178,1,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					end
				end
				SetTask(823,0)
			end
		else
			MsgBox("TÕ tæ cÇn <color=green>1 §µn Méc kiÕm<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Ng­¬i mau chuÈn bŞ kÎo qua giê lµnh.. ","no")
		end
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end



function deng()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		MsgBox("TÕ tæ cÇn <color=green>1 Chuéc Hån ®¨ng<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Cã ®ñ ch­a?","dengover","no")
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end


function dengover()
	if  (GetTask(822)>=1) and (GetTask(822)<=5)  then
		if (FindAValidIBItem(8,196,2,0)>0) and (HaveNormalItem(3,97,0,0)>=1) and (HaveNormalItem(3,98,0,0)>=1) then
			CostIBItem(FindAValidIBItem(8,196,2,0))
			DelNormalItem(3,97,0,0) 
			DelNormalItem(3,98,0,0)
			local   i=random(1,100) 
			if (i<=80) then
				i=5
			else
				i=0
			end
			SetTask(823,GetTask(823)+i) 
			SetTask(822,GetTask(822)+1)
			if (GetTask(822)>=2) and (GetTask(822)<=5)  then
				if (i>0) then
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. ","no")
				else 
					MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>"..(GetTask(822)-1).."<color>. TÕ tæ kh«ng thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. ","no")
				end
			elseif (GetTask(822)>=6) then
				SetTask(822,0)
				local j=GetTask(823) 
				if (j>=20) then 
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddNormalItem(3,86,0,0,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· tiªu diªu. B¹n nhËn ®­îc <color=green>1 tÊm tranh b¸t qu¸i ch¾p v¸<color>. ","no")
					end
				elseif (j>=15) and (j<=19) then
					local exp=GetLevel()*1000
					AddOwnExp(exp)
					AddIBBuff(200)		
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ®· ®­îc siªu ®é. B¹n nhËn ®­îc <color=green>1 lêi chóc phóc<color>. ","no")
					end
				else 
					AddNormalItem(6,1,178,1,0,0,0)				
					if (i>0) then
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ thµnh c«ng ®é thiÖn c¶m cña ChiÕn Hån t¨ng <color=green>"..i.."®iÓm<color>. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					else 
						MsgBox("§©y lµ b­íc tÕ tæ thø <color=green>5<color>. TÕ tæ kh«ng thµnh c«ng, ®é thiÖn c¶m cña ChiÕn Hån kh«ng thay ®æi. TÕ tæ ®· xong, ®é thiÖn c¶m ®­îc <color=green>"..j.."®iÓm<color>. Linh hån nµy ch­a ®­îc siªu ®é, hiÖn cßn lÈn trèn trong <color=green>tµn tro<color>. B¹n cã thÓ ®Õn chiÕn tr­êng ViÔn Cæ tiªu diÖt h¾n!","no")
					end
				end
				SetTask(823,0)
			end
		else
			MsgBox("TÕ tæ cÇn <color=green>1 Chuéc Hån ®¨ng<color>, <color=green>1 xÊp tiÒn giÊy<color>, <color=green>1 İt Hoµng töu<color>. Ng­¬i mau chuÈn bŞ kÎo qua giê lµnh.. ","no")
		end
	else
		MsgBox("ViÖc tÕ tæ cã chót trôc trÆcn. Ng­¬i h·y lµm l¹i tõ ®Çu!","no")
	end
end


function no()
		CloseDialog()
end;