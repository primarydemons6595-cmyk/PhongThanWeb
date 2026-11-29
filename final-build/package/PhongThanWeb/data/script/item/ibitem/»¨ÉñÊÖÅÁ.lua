--description: ĞÒÔË»¨ÉñÊÖÅÁ
--author: liuying
--date: 2006/3/20
--Task713¼ÇÂ¼ĞèÒªÉ¾³ıÎï¢»µÄID

function main(itemID)
	--»¨Éñ³öÏÖµÄµØÍ¼id?¾Ö±äÁ¿Ë³ĞòÒ»ÖÂ
	local maps={
					1,2,3,4,5,
					8,11,14,15,16,
					20,21,52,57,65
				}
	local mapid,x,y=GetWorldPos()
	local v=11
	local mark=CostIBItem(itemID)
	if(mark==1)then
		for i=1,15 do
			if(maps[i]==mapid)then
				local dirname={"Chİnh B¾c","§«ng B¾c","Chİnh §«ng","§«ng Nam","Chİnh Nam","T©y Nam","Chİnh T©y","T©y B¾c"}
				Talk(1,"no","NhËn ®­îc B¸ch Th¶o Linh Tª, trong Hoa ThÇn thñ ph¸ch sÏ hiÖn ra <color=green>"..dirname[GetDir(x,y,GetGlobalValue(v),GetGlobalValue(v+1))].."<color> täa ®é cña Cöu Di")
				return
			end
			v=v+2
		end
		Talk(1,"no","Hoa ThÇn thñ ph¸ch kh«ng ph¶n øng, xem ra Cöu Di kh«ng cã ë ®©y.")
	else
		Talk(1,"no","Xin x¸c nhËn b¹n cã vËt phÈm nµy vµ vÉn cßn hiÖu lùc!")
	end
end

function GetDir(x0,y0,x1,y1)
	local x = x1 - x0
	local y = y1 - y0
	--¸ù¾İtanÖµ¿´¶¯»­·½Ïò

	if(x==0 and y<0)then--Õı±±
		return(1)
	elseif(x==0 and y>0)then--ÕıÄÏ
		return(5)
	end

	local tan = y/x
	if(tan>=-2 and tan<=-0.5 and x<0 and y>0)then--Î÷ÄÏ
		return(6)
	elseif(tan>=-2 and tan<=-0.5 and x>0 and y<0)then--¶«±±
		return(2)
	elseif(tan>=0.5 and tan<=2 and x<0 and y<0)then--Î÷±±
		return(8)
	elseif(tan>=0.5 and tan<=2 and x>0 and y>0)then--¶«ÄÏ
		return(4)
	elseif(tan>-0.5 and tan<0.5 and x<=0)then--Î÷
		return(7)
	elseif(tan>-0.5 and tan<0.5 and x>=0)then--¶«
		return(3)
	elseif((tan>2 or tan<-2) and y<0)then--±±
		return(1)
	elseif((tan>2 or tan<-2) and y>0)then--ÄÏ
		return(5)
	end
	return(5)
end

function no()
	CloseDialog()
end;
