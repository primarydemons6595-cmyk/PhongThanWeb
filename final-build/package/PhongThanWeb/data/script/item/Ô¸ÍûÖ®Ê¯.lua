--description: Ô¸ÍûÖ®Ê¯
--author: yichuan
--date: 2004/7/27

function main(sel)
		if(GetTeamSize()==2)then
				MyIndex=PlayerIndex
				for i=0,15 do 
						n=GetTeamMember(i)
					
						if(n==-1)or(n==MyIndex)then
						else
								if(GetLevel()>=1)and(GetTask(9)==1)then          --ÅĞ¶ÏÁ½¸öÈËÒÑ¾­½á»é²¢ÇÒ¾­¹ıÔÂÀÏ
										PlayerIndex=n
										if(GetLevel()>=1)and(GetTask(9==1))then          --ÅĞ¶ÏÁ½¸öÈËÒÑ¾­½á»é²¢ÇÒ¾­¹ıÔÂÀÏ
												Talk(1,"","CÇu nguyÖn tr­íc Høa NguyÖn th¹ch.")
												Msg2Player("CÇu nguyÖn tr­íc Høa NguyÖn th¹ch.")
												AddNormalItem(0,0,1,1,0,0)    --½á»é×°
												PlayerIndex=MyIndex
												Talk(1,"","CÇu nguyÖn tr­íc Høa NguyÖn th¹ch.")
												Msg2Player("CÇu nguyÖn tr­íc Høa NguyÖn th¹ch.")
												AddNormalItem(0,0,1,1,0,0)    --½á»é×°
										else
												Talk(1,"","Sau khi kÕt h«n, nªn ®Õn gÆp NguyÖt L·o tr­íc, sau ®ã ®Õn cÇu nguyÖn ë Høa NguyÖn th¹ch.")
												PlayerIndex=MyIndex
												Talk(1,"","Sau khi kÕt h«n, nªn ®Õn gÆp NguyÖt L·o tr­íc, sau ®ã ®Õn cÇu nguyÖn ë Høa NguyÖn th¹ch.")
										end;
								else
										Talk(1,"","Sau khi kÕt h«n, nªn ®Õn gÆp NguyÖt L·o tr­íc, sau ®ã ®Õn cÇu nguyÖn ë Høa NguyÖn th¹ch.")
								end;
						end;
					end;
		end;
end;
