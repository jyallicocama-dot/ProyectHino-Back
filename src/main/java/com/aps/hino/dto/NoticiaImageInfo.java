package com.aps.hino.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class NoticiaImageInfo {
    private Long id;
    private String url;
    private Integer orden;
    private Boolean cover;
}
