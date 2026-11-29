--description: дцќ–
--author: yichuan
--date:2004/5/8

function  main()
		local  i=random(1,100)
		if(i<=15)then
				NewWorld(53,1546,3170)
		elseif(i<=40)then
				NewWorld(53,1634,3474)
		elseif(i<=80)then
				NewWorld(53,1864,3186)
		else
				NewWorld(54,1755,3198)
		end;
end;