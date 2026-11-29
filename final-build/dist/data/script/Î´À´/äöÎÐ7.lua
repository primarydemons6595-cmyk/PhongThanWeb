--description: дцќ–
--author: yichuan
--date:2004/5/8

function  main()
		local  i=random(1,100)
		if(i<=25)then
				NewWorld(53,1540,3492)
		elseif(i<=50)then
				NewWorld(53,1707,3234)
		elseif(i<=85)then
				NewWorld(53,1919,3498)
		else
				NewWorld(55,1760,3185)
		end;
end;