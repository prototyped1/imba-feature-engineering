# AWS Glue Studio Notebook
##### You are now running a AWS Glue Studio notebook; To start using your notebook you need to start an AWS Glue Interactive Session.


#### Optional: Run this cell to see available notebook commands ("magics").



```Python_Glue_Session
%help
```

####  Run this cell to set up and start your interactive session.



```Python_Glue_Session
%idle_timeout 2880
%glue_version 4.0
%worker_type G.1X
%number_of_workers 5

import sys
from awsglue.transforms import *
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
  
sc = SparkContext.getOrCreate()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
```

    Welcome to the Glue Interactive Sessions Kernel
    For more information on available magic commands, please type %help in any new cell.
    
    Please view our Getting Started page to access the most up-to-date information on the Interactive Sessions kernel: https://docs.aws.amazon.com/glue/latest/dg/interactive-sessions.html
    Installed kernel version: 1.0.10 
    Current idle_timeout is None minutes.
    idle_timeout has been set to 2880 minutes.
    Setting Glue version to: 4.0
    Previous worker type: None
    Setting new worker type to: G.1X
    Previous number of workers: None
    Setting new number of workers to: 5
    Trying to create a Glue session for the kernel.
    Session Type: glueetl
    Worker Type: G.1X
    Number of Workers: 5
    Idle Timeout: 2880
    Session ID: 28dc6133-ccb5-48af-8a13-3da4c7cc2223
    Applying the following default arguments:
    --glue_kernel_version 1.0.10
    --enable-glue-datacatalog true
    Waiting for session 28dc6133-ccb5-48af-8a13-3da4c7cc2223 to get into ready status...
    Session 28dc6133-ccb5-48af-8a13-3da4c7cc2223 has been created.
    


#### Read orders table into a dynamic dataframe



```Python_Glue_Session
dy_orders = glueContext.create_dynamic_frame.from_catalog(database='imba_raw_data', table_name='orders')
dy_orders.printSchema()
```

    root
    |-- order_id: long
    |-- user_id: long
    |-- eval_set: string
    |-- order_number: long
    |-- order_dow: long
    |-- order_hour_of_day: long
    |-- days_since_prior_order: double


#### Convert the DynamicFrame to a Spark DataFrame and display a sample of the data



```Python_Glue_Session
df_orders = dy_orders.toDF()
df_orders.show()
```

    +--------+-------+--------+------------+---------+-----------------+----------------------+
    |order_id|user_id|eval_set|order_number|order_dow|order_hour_of_day|days_since_prior_order|
    +--------+-------+--------+------------+---------+-----------------+----------------------+
    | 2539329|      1|   prior|           1|        2|                8|                  null|
    | 2398795|      1|   prior|           2|        3|                7|                  15.0|
    |  473747|      1|   prior|           3|        3|               12|                  21.0|
    | 2254736|      1|   prior|           4|        4|                7|                  29.0|
    |  431534|      1|   prior|           5|        4|               15|                  28.0|
    | 3367565|      1|   prior|           6|        2|                7|                  19.0|
    |  550135|      1|   prior|           7|        1|                9|                  20.0|
    | 3108588|      1|   prior|           8|        1|               14|                  14.0|
    | 2295261|      1|   prior|           9|        1|               16|                   0.0|
    | 2550362|      1|   prior|          10|        4|                8|                  30.0|
    | 1187899|      1|   train|          11|        4|                8|                  14.0|
    | 2168274|      2|   prior|           1|        2|               11|                  null|
    | 1501582|      2|   prior|           2|        5|               10|                  10.0|
    | 1901567|      2|   prior|           3|        1|               10|                   3.0|
    |  738281|      2|   prior|           4|        2|               10|                   8.0|
    | 1673511|      2|   prior|           5|        3|               11|                   8.0|
    | 1199898|      2|   prior|           6|        2|                9|                  13.0|
    | 3194192|      2|   prior|           7|        2|               12|                  14.0|
    |  788338|      2|   prior|           8|        1|               15|                  27.0|
    | 1718559|      2|   prior|           9|        2|                9|                   8.0|
    +--------+-------+--------+------------+---------+-----------------+----------------------+
    only showing top 20 rows
    
    /opt/amazon/spark/python/lib/pyspark.zip/pyspark/sql/dataframe.py:127: UserWarning: DataFrame constructor is internal. Do not directly use it.


 #### Register df_orders table to a sql table


```Python_Glue_Session
from pyspark.sql import SQLContext
df_orders.registerTempTable('orders')
```

    /opt/amazon/spark/python/lib/pyspark.zip/pyspark/sql/dataframe.py:229: FutureWarning: Deprecated in 2.0, use createOrReplaceTempView instead.


#### Run sql etl to generate user_feature_1 dataframe


```Python_Glue_Session
df_uf1 = spark.sql('SELECT user_id,Max(order_number) AS user_orders,Sum(days_since_prior_order) AS user_period,Avg(days_since_prior_order) AS user_mean_days_since_prior FROM orders GROUP BY user_id')
df_uf1.show()
```

    +-------+-----------+-----------+--------------------------+
    |user_id|user_orders|user_period|user_mean_days_since_prior|
    +-------+-----------+-----------+--------------------------+
    |     28|         25|      277.0|        11.541666666666666|
    |     29|         19|      209.0|         11.61111111111111|
    |     30|          9|      173.0|                    21.625|
    |     33|          4|       76.0|        25.333333333333332|
    |     93|         15|      178.0|        12.714285714285714|
    |    151|         12|       73.0|         6.636363636363637|
    |    171|          7|       62.0|        10.333333333333334|
    |    200|         10|      198.0|                      22.0|
    |    208|         19|      174.0|         9.666666666666666|
    |    221|         24|      267.0|        11.608695652173912|
    |    224|          4|       53.0|        17.666666666666668|
    |    232|         37|      282.0|         7.833333333333333|
    |    248|         59|      358.0|         6.172413793103448|
    |    262|         46|      328.0|         7.288888888888889|
    |    269|          4|       90.0|                      30.0|
    |    271|         16|      285.0|                      19.0|
    |    295|         24|      124.0|         5.391304347826087|
    |    300|         39|      234.0|         6.157894736842105|
    |    325|          8|      121.0|        17.285714285714285|
    |    347|          4|       29.0|         9.666666666666666|
    +-------+-----------+-----------+--------------------------+
    only showing top 20 rows


#### Write data into s3


```Python_Glue_Session
df_uf1.repartition(1).write.mode('overwrite').format('parquet').save("s3://imba-gwen/features/user_features_1/")
```

    



```Python_Glue_Session
dy_op = glueContext.create_dynamic_frame.from_catalog(database='imba_raw_data', table_name='order_products')
df_op = dy_op.toDF()
df_op.registerTempTable('order_products')
```

    


#### Read order_products table and register as SQL temp table

#### Create order_products_prior — join orders + order_products where eval_set = 'prior'


```Python_Glue_Session
df_op_prior = spark.sql("""
    SELECT a.*,
           b.product_id,
           b.add_to_cart_order,
           b.reordered
    FROM orders a
    JOIN order_products b
      ON a.order_id = b.order_id
    WHERE a.eval_set = 'prior'
""")
df_op_prior.show()
```

    +--------+-------+--------+------------+---------+-----------------+----------------------+----------+-----------------+---------+
    |order_id|user_id|eval_set|order_number|order_dow|order_hour_of_day|days_since_prior_order|product_id|add_to_cart_order|reordered|
    +--------+-------+--------+------------+---------+-----------------+----------------------+----------+-----------------+---------+
    |      28|  98256|   prior|          29|        3|               13|                   6.0|     47209|               12|        1|
    |      33| 119866|   prior|           6|        1|               18|                  21.0|     40063|                9|        1|
    |      93| 130239|   prior|          15|        6|               10|                  19.0|     28454|                3|        1|
    |     151| 191401|   prior|          15|        6|                7|                   7.0|     46931|                1|        0|
    |     171| 204184|   prior|           2|        5|               12|                  30.0|     48226|                2|        0|
    |     224| 109534|   prior|           6|        0|               14|                  13.0|       148|                2|        1|
    |     232|  56896|   prior|           1|        6|               14|                  null|     17794|               15|        0|
    |     364| 120742|   prior|          29|        2|               11|                   5.0|     39877|                3|        1|
    |     406|  51849|   prior|           5|        5|                9|                  19.0|     43713|                9|        1|
    |     416|  34870|   prior|          13|        4|               13|                   3.0|     30639|                1|        0|
    |     446|  22274|   prior|          93|        5|               13|                   0.0|     26209|                4|        1|
    |     501|  86142|   prior|          40|        2|               12|                  16.0|     27966|               12|        1|
    |     582| 193223|   prior|           6|        2|               19|                  10.0|      9076|                2|        1|
    |     582| 193223|   prior|           6|        2|               19|                  10.0|     47626|               22|        0|
    |     585| 137128|   prior|           5|        0|               18|                   7.0|     16797|                7|        1|
    |     588| 145181|   prior|          11|        2|               15|                   6.0|     28985|                3|        1|
    |     616|  35556|   prior|           4|        6|               17|                  30.0|     24097|                4|        1|
    |     624| 193012|   prior|          11|        1|               14|                   3.0|      5994|                3|        0|
    |     633|  54591|   prior|           5|        1|               14|                   5.0|     19678|                3|        0|
    |     670| 196898|   prior|           1|        5|               13|                  null|     24964|                8|        0|
    +--------+-------+--------+------------+---------+-----------------+----------------------+----------+-----------------+---------+
    only showing top 20 rows



```Python_Glue_Session
df_op_prior.repartition(1).write.mode('overwrite').format('parquet').save('s3://imba-gwen/features/order_products_prior/')
```

    


## Homework: Write the user_feature_2, up_features and prd_features to s3 with parquet format

#### Register order_products_prior as a SQL temp table


```Python_Glue_Session
df_op_prior.registerTempTable('order_products_prior')
```

    


#### Run SQL ETL to generate user_features_2 dataframe


```Python_Glue_Session
df_uf2 = spark.sql("""
    SELECT user_id,
           COUNT(product_id)                                          AS user_total_products,
           COUNT(DISTINCT product_id)                                 AS user_distinct_products,
           SUM(reordered) / SUM(CASE WHEN order_number > 1 THEN 1 ELSE 0 END) AS user_reorder_ratio
    FROM order_products_prior
    GROUP BY user_id
""")
df_uf2.show()
```

    +-------+-------------------+----------------------+-------------------+
    |user_id|user_total_products|user_distinct_products| user_reorder_ratio|
    +-------+-------------------+----------------------+-------------------+
    |  94998|                 39|                    34|            0.15625|
    |  51680|                144|                    71| 0.5367647058823529|
    | 135385|                560|                   146| 0.7680890538033395|
    | 151742|               1016|                   172| 0.8499496475327291|
    |  50564|                323|                   131| 0.6114649681528662|
    | 169784|                521|                   197|  0.629126213592233|
    |  98903|                296|                   137| 0.5618374558303887|
    | 170718|                141|                    56| 0.6159420289855072|
    | 135898|                528|                   107| 0.8206627680311891|
    | 157757|                494|                    94|  0.814663951120163|
    | 116841|                184|                    87| 0.5542857142857143|
    |   3154|                834|                   145| 0.8464373464373465|
    |  25328|                225|                   118|0.49767441860465117|
    | 167681|               1098|                   304| 0.7399813606710158|
    | 177809|                 23|                    18| 0.4166666666666667|
    | 203225|                923|                   194|  0.804635761589404|
    | 186561|                 99|                    80|0.20652173913043478|
    | 101099|                427|                   104| 0.7672209026128266|
    |  60033|                739|                   229| 0.6948228882833788|
    |  98833|                591|                   182|  0.711304347826087|
    +-------+-------------------+----------------------+-------------------+
    only showing top 20 rows


#### Write user_features_2 to S3


```Python_Glue_Session
df_uf2.repartition(1).write.mode('overwrite').format('parquet').save('s3://imba-gwen/features/user_features_2/')
```

    


#### Run SQL ETL to generate up_features dataframe (user-product level)


```Python_Glue_Session
df_up = spark.sql("""
    SELECT user_id,
           product_id,
           COUNT(order_id)             AS up_orders,
           MIN(order_number)           AS up_first_order,
           MAX(order_number)           AS up_last_order,
           AVG(add_to_cart_order)      AS up_avg_cart_position
    FROM order_products_prior
    GROUP BY user_id, product_id
""")
df_up.show()
```

    +-------+----------+---------+--------------+-------------+--------------------+
    |user_id|product_id|up_orders|up_first_order|up_last_order|up_avg_cart_position|
    +-------+----------+---------+--------------+-------------+--------------------+
    |  86142|     42508|        5|            30|           40|                13.8|
    | 137989|     25718|        2|             7|            8|                 8.0|
    |  22068|      4207|        1|            14|           14|                 4.0|
    | 205787|     21903|       15|            12|           73|   8.066666666666666|
    | 136134|     17568|        3|            45|           52|  15.666666666666666|
    |  12523|     35193|        3|             4|            8|                 9.0|
    | 155229|     13176|       20|             1|           25|                 3.9|
    |  18631|     30450|        4|            81|           94|                 5.5|
    | 165879|     19429|        4|             1|           20|                5.75|
    |  19500|      1398|       28|            15|           84|   4.607142857142857|
    | 183535|      4472|        8|             3|           11|               1.875|
    |  38559|     18362|       40|             2|           55|                5.95|
    | 181153|     31562|        2|            14|           24|                 4.5|
    |  77287|     24759|        2|             1|            6|                13.0|
    | 195657|     22124|        8|             1|           14|                 8.0|
    |  98750|     21863|        1|             7|            7|                 7.0|
    |  31324|     18465|        3|             2|            4|   7.666666666666667|
    | 199862|      1194|        9|             1|            9|   9.777777777777779|
    |  41752|     29195|        3|            12|           14|  13.333333333333334|
    | 144889|     26314|        3|            23|           87|   4.333333333333333|
    +-------+----------+---------+--------------+-------------+--------------------+
    only showing top 20 rows


#### Write up_features to S3


```Python_Glue_Session
df_up.repartition(1).write.mode('overwrite').format('parquet').save('s3://imba-gwen/features/up_features/')
```

    


#### Run SQL ETL to generate prd_features dataframe (product level)


```Python_Glue_Session
df_prd = spark.sql("""
    SELECT product_id,
           COUNT(order_id)                                          AS prd_count,
           SUM(reordered)                                           AS prd_reorders,
           SUM(CASE WHEN product_seq_time = 1 THEN 1 ELSE 0 END)   AS prd_first_orders,
           SUM(CASE WHEN product_seq_time = 2 THEN 1 ELSE 0 END)   AS prd_second_orders
    FROM (
        SELECT *,
               ROW_NUMBER() OVER (
                   PARTITION BY user_id, product_id
                   ORDER BY order_number
               ) AS product_seq_time
        FROM order_products_prior
    ) t
    GROUP BY product_id
""")
df_prd.show()
```

    +----------+---------+------------+----------------+-----------------+
    |product_id|prd_count|prd_reorders|prd_first_orders|prd_second_orders|
    +----------+---------+------------+----------------+-----------------+
    |     35951|    57895|       43875|           14020|             8244|
    |     13780|     5136|        1712|            3424|              861|
    |     10921|       39|           8|              31|                6|
    |     47626|   152657|      106255|           46402|            27195|
    |     39275|   100060|       62922|           37138|            19091|
    |     43504|    11110|        7378|            3732|             1852|
    |     32912|      520|         316|             204|               87|
    |     33731|    45238|       27635|           17603|             8226|
    |     47766|   176815|      134044|           42771|            27429|
    |     32839|     3385|        1581|            1804|              642|
    |     31846|      971|         617|             354|              170|
    |      1025|    11930|        6053|            5877|             2345|
    |     37987|      138|          27|             111|               18|
    |     38293|    26721|       17179|            9542|             4745|
    |     28842|    45530|       25877|           19653|             8945|
    |     25647|     5158|        2428|            2730|              960|
    |     18288|    13086|        7978|            5108|             2137|
    |     27454|     4659|        3250|            1409|              741|
    |     41593|     6315|        2561|            3754|             1087|
    |     11262|      864|         399|             465|              155|
    +----------+---------+------------+----------------+-----------------+
    only showing top 20 rows


#### Write prd_features to S3


```Python_Glue_Session
df_prd.repartition(1).write.mode('overwrite').format('parquet').save('s3://imba-gwen/features/prd_features/')
```

    



```Python_Glue_Session

```
