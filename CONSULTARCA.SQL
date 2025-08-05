SELECT 
    NOME,
    QTCLIPOS,
    PVENDA,
    QT,
    TOTPESO,
    QTDIAS,
    ROUND(PVENDA / QTDIAS, 2) AS MEDIA_DIARIA, 
    ROUND(QT / QTDIAS ) AS MEDIA_I_DIARIO
FROM (
    SELECT 
        PCUSUARI.NOME, 
        
        -- Quantidade de clientes distintos
        COUNT(DISTINCT PCPEDC.CODCLI) AS QTCLIPOS,
        
        -- Total vendido
        ROUND(SUM(
            NVL(PCPEDI.QT, 0) * (
                NVL(PCPEDI.PVENDA, 0) + 
                NVL(PCPEDI.VLOUTRASDESP, 0) + 
                NVL(PCPEDI.VLFRETE, 0)
            )
        ), 2) AS PVENDA,
        
        -- Quantidade total de produtos vendidos
        SUM(PCPEDI.QT) AS QT,
        
        -- Peso total vendido
        SUM(ROUND(
            NVL(PCPRODUT.PESOBRUTO, 0) * NVL(PCPEDI.QT, 0), 
        2)) AS TOTPESO,

        -- Dias úteis reais entre as datas
        (
            SELECT COUNT(*)
            FROM PCDATAS
            WHERE 
                DATA BETWEEN TO_DATE(:DATAI, 'DD/MM/YYYY') AND TO_DATE(:DATAF, 'DD/MM/YYYY')
                AND DIAUTIL = 'S'
        ) AS QTDIAS

    FROM 
        PCPEDI, PCPEDC, PCUSUARI, PCPRODUT, PCFORNEC,
        PCDEPTO, PCCLIENT, PCATIVI, PCPRACA, PCSUPERV

    WHERE 
        PCPEDI.NUMPED = PCPEDC.NUMPED
        AND PCUSUARI.CODSUPERVISOR NOT IN ('9999')
        AND PCPEDC.DATA BETWEEN TO_DATE(:DATAI, 'DD/MM/YYYY') AND TO_DATE(:DATAF, 'DD/MM/YYYY')
        AND PCPEDC.CODFILIAL IN ('1')
        AND PCPEDC.CONDVENDA IN (1, 2, 3, 7, 9, 14, 15, 17, 18, 19, 98)
        AND NVL(PCPEDI.BONIFIC, 'N') = 'N' 
        AND PCPEDC.CODCLI = PCCLIENT.CODCLI
        AND PCCLIENT.CODATV1 = PCATIVI.CODATIV(+)
        AND PCPEDC.DTCANCEL IS NULL
        AND PCPEDC.CODUSUR = PCUSUARI.CODUSUR 
        AND PCPEDI.CODPROD = PCPRODUT.CODPROD
        AND PCPRODUT.CODEPTO = PCDEPTO.CODEPTO(+)
        AND PCPRODUT.CODFORNEC = PCFORNEC.CODFORNEC(+)
        AND PCPEDC.CODPRACA = PCPRACA.CODPRACA(+)
        AND PCUSUARI.CODSUPERVISOR = PCSUPERV.CODSUPERVISOR(+)

    GROUP BY 
        PCPEDC.CODUSUR, 
        PCUSUARI.NOME
)
