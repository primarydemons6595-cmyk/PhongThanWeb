--description: 观音水--减少pk显示值2
--author: liuying	
--date: 2006/1/18

function main(itemid)
	local v=GetPK()
	if(v>=1231)then
		v=517
	elseif(v>=518)and(v<=1230)then
		v=215
	elseif(v>=216)and(v<=517)then
		v=87
	elseif(v>=88)and(v<=215)then
		v=33
	elseif(v>=34)and(v<=87)then
		v=10
	elseif(v>=1)and(v<=33)then
		v=0
	end;
	SetPK(v)
	CostIBItem(itemid)
end;