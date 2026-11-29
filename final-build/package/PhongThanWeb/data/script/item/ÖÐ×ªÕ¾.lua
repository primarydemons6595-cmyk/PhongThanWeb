--description: SuperTrap
--author: yichuan
--date: 2004/6/29

function main(sel)
			Say(10286,5,"Sïng Thµnh ®¹i doanh/ccdy","Ngäc H­ cung/yxg","Xi V­u mé/cym","TriÒu Ca/cg","T©y Kú/xq")
end;


function ccdy()--³ç³Ç
				local i=random(1,3)
				if ( i==1)then
						NewWorld(2,1608,3196)
				end;
				if(i==2)then
						NewWorld(2,1591,3165)
				end;
				if(i==3)then
						NewWorld(2,1623,3213)
				end;
		CloseDialog()
end;

function yxg()--ÓñÐé¹¬
				local i=random(1,3)
				if ( i==1)then
						NewWorld(3,1692,3138)
				end;
				if(i==2)then
						NewWorld(3,1689,3153)
				end;
				if(i==3)then
						NewWorld(3,1710,3110)
				end;
		CloseDialog()
end;

function cym()--ò¿ÓÈÄ¹
				local i=random(1,3)
				if ( i==1)then
						NewWorld(4,1573,3229)
				end;
				if(i==2)then
						NewWorld(4,1554,3227)
				end;
				if(i==3)then
						NewWorld(4,1573,3262)
				end;
		CloseDialog()
end;

function  cg()--³¯¸è
				local i=random(1,3)
				if ( i==1)then
						NewWorld(21,1723,3075)
				end;
				if(i==2)then
						NewWorld(21,1735,3027)
				end;
				if(i==3)then
						NewWorld(21,1725,3106)
				end;
		CloseDialog()
end;

function  xq()--Î÷áª
				local i=random(1,3)
				if ( i==1)then
						NewWorld(20,1452,3086)
				end;
				if(i==2)then
						NewWorld(20,1437,3093)
				end;
				if(i==3)then
						NewWorld(20,1470,3106)
				end;
		CloseDialog()
end;

function  no()
		CloseDialog()
end;
