SELECT top 10 * FROM STG.DIMPRODUCT
select  * from dw.DIMPRODUCT


truncate table dw.DIMPRODUCT




EXEC dw.usp_SCD2
    @StagingTable = 'stg.DimProduct',
    @TargetTable = 'dw.DimProduct',
    @BusinessKey = 'ProductID',
    @BusinessColumns ='ProductID,SKUCode,ProductName,ShortDescription,CostPrice,MRP,StandardSellingPrice,TaxPercent'

    

    truncate table dw.DimProduct
    select * from dw.DimProduct
GO



ALTER TABLE DW.DIMPRODUCT
DROP COLUMN HASHVALUE