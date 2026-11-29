--description:ïÚ³µ
--author:ÈÙ½¯·É
--data:2004.7.27

function main()
	SetGlobalValue(422,0)
		local d= GetGlobalValue(426)--Çå³ýïÚÊ¦
		if (d > 0) then
			DelNpc(d)
		SetGlobalValue(426,0)
		end;
end;

