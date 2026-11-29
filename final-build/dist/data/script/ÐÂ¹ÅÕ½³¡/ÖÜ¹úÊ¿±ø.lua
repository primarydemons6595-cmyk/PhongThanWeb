--description: ÖÜ¹úÊ¿±ø
--author: »ÆÁÁ
--date: 2005-04-27

function main()
	local i=random(1,2)
	if 1==i then 
		Talk(1,"no",10856)
	else
		Talk(1,"no",10857)
	end;
end;

function   no()
	CloseDialog();
end;