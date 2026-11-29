--description: дцќ–
--author: yichuan
--date:2004/5/8

function  main()
		local  i=random(1,100)
		if(i<=50)then
				NewWorld(53,1655,3226)
		elseif(i<=80)then
				NewWorld(53,1800,3009)
		elseif(i<=95)then
				NewWorld(53,1815,3386)
		else
				NewWorld(56,1784,3187)
		end;
end;