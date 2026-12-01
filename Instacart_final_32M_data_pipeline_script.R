library(tidyverse)
library(readr)

data_raw<- read_csv(file.choose())
data_raw

glimpse(data_raw)

cleaned_instacart_32M_product_data<- data_raw %>%
  mutate(
    order_id = as.integer(order_id),
    product_id = as.integer(product_id),
    add_to_cart_order = as.integer(add_to_cart_order),
    reordered = as.integer(reordered)
  ) %>% filter(add_to_cart_order > 0 & reordered %in% c(0,1),
               !is.na(order_id),
               !is.na(product_id),
               
               !is.na(add_to_cart_order),
               !is.na(reordered)
               ) %>% distinct(product_id,order_id,.keep_all = TRUE) %>%
  group_by(product_id) %>%
  summarise(
    Total_add_to_cart = sum(add_to_cart_order),
    Total_Reordered = sum(reordered),
    Total_Products = n(),
    .groups = 'drop'
  ) %>% arrange(desc(Total_Products))

cleaned_instacart_32M_product_data
glimpse(cleaned_instacart_32M_product_data)

write.csv(cleaned_instacart_32M_product_data,
          'Inatacart_final_32M_product_data_pipeline.csv',
          row.names = FALSE)
getwd()
