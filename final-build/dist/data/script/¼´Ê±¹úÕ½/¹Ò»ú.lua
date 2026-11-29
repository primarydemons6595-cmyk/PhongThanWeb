--城市挂机脚本
--Author:liuhongbo

function main(nPlayerLevel, nCityLevel)
	local nExp = 0
	if (nCityLevel==1) then
         nExp= nPlayerLevel * 14;          
	elseif (nCityLevel==2) then
		 nExp= nPlayerLevel * 16;
    elseif (nCityLevel==3) then
		 nExp= nPlayerLevel * 18;
    elseif (nCityLevel==4) then
		 nExp= nPlayerLevel * 20;
	end;
	return nExp;
end;