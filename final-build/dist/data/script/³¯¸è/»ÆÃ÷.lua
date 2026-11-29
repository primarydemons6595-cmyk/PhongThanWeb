--description:npc
--author: zhujialiang
--date:2005/4/13

function  main()
	tasks = 
	{

		{"TrÔng sinh","renwu0";show=1}
	}

		SayTask(11118,tasks)
end;


function renwu0()
	local count =0
	for x=0,20 do
		for y=1,10 do
			count = count + HaveItem2(0,10,x,y)
		end
	end
	if (count == 1) then
		renwu1()
	else
		Talk(1,"no","N’u ng≠¨i c„ thÛ c≠Ïi mµu xanh c p 55 trÎ l™n vµ <color=green>B∏ Lπc k›nh<color> Æºng c p t≠¨ng ¯ng ta c„ th” giÛp hÂi sinh B∏ Lπc nh∑n cÔng Æºng c p. N’u th t bπi thÛ c≠Ïi sœ bi’n m t. <color=red>Xin x∏c nhÀn trong hµnh trang chÿ c„ mÈt thÛ c≠Ïi mµu xanh<color>. H◊nh nh≠ vÀt ph»m cÒa ng≠¨i kh´ng phÔ hÓp y™u c«u!")
	end
end

function   renwu1()
		if(HaveItem2(0,10,0,1)>=1)or(HaveItem2(0,10,1,1)>=1)or(HaveItem2(0,10,2,1)>=1)then
		MsgBox("ThÛ c≠Ïi c p 10 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,2)>=1)or(HaveItem2(0,10,1,2)>=1)or(HaveItem2(0,10,2,2)>=1)then
		MsgBox("ThÛ c≠Ïi c p 15 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,3)>=1)or(HaveItem2(0,10,1,3)>=1)or(HaveItem2(0,10,2,3)>=1)then
		MsgBox("ThÛ c≠Ïi c p 20 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,4)>=1)or(HaveItem2(0,10,1,4)>=1)or(HaveItem2(0,10,2,4)>=1)then
		MsgBox("ThÛ c≠Ïi c p 25 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,5)>=1)or(HaveItem2(0,10,1,5)>=1)or(HaveItem2(0,10,2,5)>=1)then
		MsgBox("ThÛ c≠Ïi c p 30 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,6)>=1)or(HaveItem2(0,10,1,6)>=1)or(HaveItem2(0,10,2,1)>=6)then
		MsgBox("ThÛ c≠Ïi c p 35 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,7)>=1)or(HaveItem2(0,10,1,7)>=1)or(HaveItem2(0,10,2,7)>=1)then
		MsgBox("ThÛ c≠Ïi c p 40 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,8)>=1)or(HaveItem2(0,10,1,8)>=1)or(HaveItem2(0,10,2,8)>=1)then
		MsgBox("ThÛ c≠Ïi c p 45 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,9)>=1)or(HaveItem2(0,10,1,9)>=1)or(HaveItem2(0,10,2,9)>=1)then
		MsgBox("ThÛ c≠Ïi c p 50 kh´ng th” hÂi sinh.","no")
		elseif(HaveItem2(0,10,0,10)>=1)or(HaveItem2(0,10,1,10)>=1)or(HaveItem2(0,10,2,10)>=1)then
		MsgBox("HÂi sinh thÛ c≠Ïi c p 55 c«n <color=green>B∏ Lπc k›nh c p 10<color>!","hecheng3","no")
		elseif(HaveItem2(0,10,3,10)>=1)or(HaveItem2(0,10,6,10)>=1)or(HaveItem2(0,10,9,10)>=1)then
		MsgBox("HÂi sinh thÛ c≠Ïi c p 60 c«n <color=green>B∏ Lπc k›nh c p 11<color>!","hecheng3","no")
		elseif(HaveItem2(0,10,4,10)>=1)or(HaveItem2(0,10,7,10)>=1)or(HaveItem2(0,10,10,10)>=1)then
		MsgBox("HÂi sinh thÛ c≠Ïi c p 70 c«n <color=green>B∏ Lπc k›nh c p 12<color>!","hecheng3","no")
		elseif(HaveItem2(0,10,5,10)>=1)or(HaveItem2(0,10,8,10)>=1)or(HaveItem2(0,10,11,10)>=1)then
		MsgBox("HÂi sinh thÛ c≠Ïi c p 80 c«n <color=green>B∏ Lπc k›nh c p 13<color>!","hecheng3","no")
		else
		MsgBox("N’u ng≠¨i c„ thÛ c≠Ïi mµu xanh c p 55 trÎ l™n vµ <color=green>B∏ Lπc k›nh<color> c„ Æºng c p t≠¨ng ¯ng ta c„ th” giÛp hÂi sinh B∏ Lπc nh∑n cÔng Æºng c p. N’u th t bπi thÛ c≠Ïi sœ bi’n m t.","no")
		end;
end;


function       hecheng3()
			if(HaveItem2(0,10,0,10)>=1)and(FindAValidIBItem(8,167,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,0,10)
				CostIBItem(FindAValidIBItem(8,167,2,0))
				local  i=random(1,1) --≠◊ßÔ¶®•≤©w∑|¶®•\
				if(i~=1)then
					AddNormalItem(3,45,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 9<color>")
				else
					AddNormalItem(3,46,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 10<color>")
				end;
			elseif(HaveItem2(0,10,1,10)>=1)and(FindAValidIBItem(8,167,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,1,10)
				CostIBItem(FindAValidIBItem(8,167,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,45,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 9<color>")
				else
					AddNormalItem(3,46,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 10<color>")
				end;
			elseif(HaveItem2(0,10,2,10)>=1)and(FindAValidIBItem(8,167,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,2,10)
				CostIBItem(FindAValidIBItem(8,167,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,45,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 9<color>")
				else
					AddNormalItem(3,46,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 10<color>")
				end;
			elseif(HaveItem2(0,10,3,10)>=1)and(FindAValidIBItem(8,168,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,3,10)
				CostIBItem(FindAValidIBItem(8,168,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,46,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 10<color>")
				else
					AddNormalItem(3,47,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 11<color>")
				end;
			elseif(HaveItem2(0,10,6,10)>=1)and(FindAValidIBItem(8,168,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,6,10)
				CostIBItem(FindAValidIBItem(8,168,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,46,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 10<color>")
				else
					AddNormalItem(3,47,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 11<color>")
				end;
			elseif(HaveItem2(0,10,9,10)>=1)and(FindAValidIBItem(8,168,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,9,10)
				CostIBItem(FindAValidIBItem(8,168,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,46,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 10<color>")
				else
					AddNormalItem(3,47,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 11<color>")
				end;
			elseif(HaveItem2(0,10,4,10)>=1)and(FindAValidIBItem(8,169,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,4,10)
				CostIBItem(FindAValidIBItem(8,169,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,47,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 11<color>")
				else
					AddNormalItem(3,48,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 12<color>")
				end;
			elseif(HaveItem2(0,10,7,10)>=1)and(FindAValidIBItem(8,169,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,7,10)
				CostIBItem(FindAValidIBItem(8,169,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,47,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 11<color>")
				else
					AddNormalItem(3,48,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 12<color>")
				end;
			elseif(HaveItem2(0,10,10,10)>=1)and(FindAValidIBItem(8,169,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,10,10)
				CostIBItem(FindAValidIBItem(8,169,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,47,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 11<color>")
				else
					AddNormalItem(3,48,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 12<color>")
				end;
			elseif(HaveItem2(0,10,5,10)>=1)and(FindAValidIBItem(8,170,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,5,10)
				CostIBItem(FindAValidIBItem(8,170,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,48,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 12<color>")
				else
					AddNormalItem(3,49,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 13<color>")
				end;
			elseif(HaveItem2(0,10,8,10)>=1)and(FindAValidIBItem(8,170,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,8,10)
				CostIBItem(FindAValidIBItem(8,170,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,48,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 12<color>")
				else
					AddNormalItem(3,49,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 13<color>")
				end;
			elseif(HaveItem2(0,10,11,10)>=1)and(FindAValidIBItem(8,170,2,0)>=1)then
				Talk(1,"no","ß©y lµ B∏ Lπc nh∑n cÒa ng≠¨i.")
				DelItem2(0,10,11,10)
				CostIBItem(FindAValidIBItem(8,170,2,0))
				local  i=random(1,1)
				if(i~=1)then
					AddNormalItem(3,48,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 12<color>")
				else
					AddNormalItem(3,49,0,0,0,0)
					TopMessage("Bπn nhÀn Æ≠Óc <color=green>B∏ Lπc nh∑n c p 13<color>")
				end;
			else
			Talk(1,"no","Thi’u nguy™n li÷u kh´ng th” ti’n hµnh hÂi sinh!")
			end;
end;



function  no()
	CloseDialog()
end;
