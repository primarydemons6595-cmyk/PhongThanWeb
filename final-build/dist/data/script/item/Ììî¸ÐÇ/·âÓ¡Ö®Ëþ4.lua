--description
--author: yichuan
--date:2004/7/7

names ={
	{[0]="Thiªn Kh«ng Tinh";"Thiªn Tèc Tinh","Thiªn DŞ Tinh","Thiªn S¸t Tinh","Thiªn Vi Tinh","Thiªn Cøu Tinh"},
	{[0]="\\script\\item\\Ììî¸ĞÇ\\Ìì¿ÕĞÇ";"\\script\\item\\Ììî¸ĞÇ\\ÌìËÙĞÇ","\\script\\item\\Ììî¸ĞÇ\\ÌìÒìĞÇ",
	"\\script\\item\\Ììî¸ĞÇ\\ÌìÉ±ĞÇ","\\script\\item\\Ììî¸ĞÇ\\ÌìÎ¢ĞÇ","\\script\\item\\Ììî¸ĞÇ\\Ìì¾¿ĞÇ"}
}

function  main()
		local task_val = GetTask(53)
		local task_step = GetByte(task_val, 2)
		local task_state = GetByte(task_val, 1)
		if(task_state==1)and(HaveEventItem(42)==1)and(floor(task_step/6)==3)then
				local j = GetGlobalValue(76)
				if (j < 0)or(j >= 5) then
					j = 0
				else
					j = j + 1
				end
				SetGlobalValue(76,j)			

				local  x,y,id=GetPos()
				local super = 123
				local lvl = 60
				if j ==	5 then
					super = 124
					lvl = 80
				end
			
				local k=AddNpc(super,lvl,id, x+10, y+10)
				SetNpcName(k,names[1][j])
				SetNpcScript(k, names[2][j]..".lua")
			
				DelEventItem(42)
				AddEventItem(43)
				SetTask(53,SetByte(task_val,1,2))
				Msg2Player("Th¶ 1 C­¬ng Tinh.")
		end;
end;
